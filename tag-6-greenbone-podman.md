# Tag 6 – Greenbone Community Edition auf Podman

**Schritt 4** · System: VM2 `lab-podman` (Podman **rootless** als Benutzer `schulung`, ohne sudo) · VM1 läuft als Ziel weiter

## Lernziele

- den Greenbone-Community-Stack mit **rootless Podman** als normaler Benutzer betreiben, ohne sudo
- die einmaligen Admin-Vorbereitungen dafür begründen (Linger, Port 443, Platz in `/home`, Kryptorichtlinie)
- erklären, warum Post-Quanten-Kryptografie schon heute wichtig ist und wo man sie produktiv einsetzen kann
- die Greenbone-Oberfläche auf **TLS 1.3 mit hybridem Post-Quanten-Schlüsselaustausch** festlegen und das nachweisen
- erklären, wie `podman compose` funktioniert (Provider `docker-compose` bzw. `podman-compose`, Podman-API-Socket)
- einen typischen Start-Fehler (Volume-Rechte, Startreihenfolge) an den Logs erkennen und beheben
- den Stack von außen sicher erreichen (SSH-Tunnel), Admin-Passwort setzen, Feed-Status prüfen
- Autostart nach Reboot einrichten, Ressourcen und Container im Blick behalten
- erklären, wie die Greenbone-Container miteinander reden (Unix-Sockets, Netz mit DNS-Namen, gemeinsame Volumes) und es am laufenden Stack nachweisen
- das rootless-Netzwerk nachweisen (eigener Netz-Namespace, pasta, rootlessport) und mit Docker vergleichen
- die Grenzen des Scanners im rootless-Betrieb kennen
- die Erreichbarkeit des Ziels auf VM1 aus dem Scanner-Container heraus prüfen

## Zeitplan

| Zeit | Block |
|---|---|
| 09:00 | Wiederholung Tag 5 (rootless vs. rootful, Quadlet) |
| 09:15 | Theorie: Warum Post-Quanten-Kryptografie? · Hands-on 1: Vorbereitung – Admin-Schritte, Podman-Socket, Compose-Provider, TLS 1.3/PQ |
| 09:45 | Hands-on 2: Images ziehen, Stack starten (**Feed lädt im Hintergrund**) |
| 10:30 | Hands-on 3: Fehlerbild „gvmd startet nicht“ – Diagnose (geführt) |
| 11:15 | Hands-on 4: Überblick: Container, Volumes, Netz, Ressourcen |
| 12:00 | Mittag |
| 13:00 | Theorie + Hands-on 4b: Wie die Greenbone-Container miteinander reden |
| 13:45 | Hands-on 5: Netzwerk und NAT unter Podman, Scanner → Ziel |
| 14:30 | Hands-on 6: Zugriff per SSH-Tunnel, Passwort, Feed-Status |
| 15:15 | Hands-on 7: Autostart, Neustarttest, Sicherung |
| 16:00 | Kontrollfragen, **Snapshot `t6-greenbone-podman`** (mit geladenem Feed!) |

---

## Theorie – Wie läuft eine Compose-Datei unter Podman? (15 min)

`podman compose` ist ein **Wrapper**. Er ruft einen „Compose-Provider“ auf, und zwar den ersten, den er findet:

1. `docker-compose` (das offizielle Compose von Docker, als Programm oder Plugin unter `/usr/libexec/docker/cli-plugins/`)
2. `podman-compose` (Python-Nachbau aus EPEL)

Wird **`docker-compose`** verwendet, braucht es **keinen Docker-Daemon**. Podman stellt über `podman.socket` eine **Docker-kompatible API** bereit, und `podman compose` setzt dafür automatisch `DOCKER_HOST` auf diesen Socket:

```
podman compose ──► docker-compose ──(Docker-API)──► /run/user/1000/podman/podman.sock ──► Podman ──► Container
                                                    (Socket des Benutzers, kein root)
```

**Empfehlung für Greenbone:** `docker-compose` als Provider. Es setzt die Compose-Spezifikation vollständig um: Startreihenfolge mit `condition: service_healthy/service_completed_successfully`, `deploy.restart_policy` und Volume-Rechte. Mit `podman-compose` 1.5 (EPEL, Stand Dez. 2026) startet `gvmd` in diesem Stack nicht. Das zeigen wir in Hands-on 3 bewusst als Lernbeispiel.

### Warum rootless?

Der ganze Stack läuft unter dem normalen Benutzer `schulung`. Der TN braucht für den Betrieb **kein sudo**: starten, stoppen, Logs, Shell im Container, Feed-Update, Sicherung. Root ist nur für die einmalige Einrichtung nötig.

- **Sicherheit:** root im Container ist auf dem Host der Benutzer `schulung` bzw. eine unprivilegierte UID aus `/etc/subuid`. Ein Ausbruch aus dem Scanner-Container landet nicht als root auf dem Host.
- **firewalld gilt:** Veröffentlichte Ports sind normale Sockets eines Benutzerprozesses. Die Docker-Falle aus Tag 4 (Ports an der Firewall vorbei) gibt es rootless nicht.
- **Alles an einem Ort:** Images, Volumes und Konfiguration liegen unter `/home/schulung`.

Was rootless anders ist (alles auf EL9 nachgemessen):

| | rootful (root) | rootless (Benutzer) |
|---|---|---|
| Daten | `/var/lib/containers` | `~/.local/share/containers` (Greenbone: ca. 35 GB, **`/home` muss groß genug sein**, siehe Tag 0) |
| Compose-Netz | Bridge im Host, NAT-Regeln im Host (netavark) | Bridge und NAT-Regeln in einem **eigenen Netz-Namespace** des Benutzers, nach außen über **pasta** |
| Veröffentlichte Ports | DNAT-Regeln, **umgehen firewalld** | Prozess `rootlessport` lauscht auf dem Host, **firewalld gilt** |
| Ports < 1024 (nginx: 443) | erlaubt | erst nach `sysctl net.ipv4.ip_unprivileged_port_start=443` |
| Absender-IP beim Ziel | IP von VM2 (MASQUERADE) | IP von VM2 (pasta öffnet die Verbindung als Benutzerprozess) |
| Raw-Pakete des Scanners | gehen unverändert hinaus | pasta übersetzt sie, siehe „Grenzen des Scanners“ in Hands-on 5 |
| Autostart | Systemdienst | **Benutzerdienst** + `loginctl enable-linger` |
| UID im Container 1001 (gvmd) | auf dem Host 1001 | auf dem Host 101000 (aus `/etc/subuid`) |

---

## Theorie – Warum Post-Quanten-Kryptografie? (20 min)

**Das Problem.** Fast jede verschlüsselte Verbindung (HTTPS, SSH, VPN) handelt ihren Sitzungsschlüssel heute mit elliptischen Kurven oder RSA aus (X25519, ECDH, RSA) und weist sich mit Signaturen derselben Familien aus (ed25519, ECDSA, RSA). Ein ausreichend großer Quantencomputer bricht diese Verfahren mit dem **Shor-Algorithmus**. Symmetrische Verfahren wie AES-256 und Hashfunktionen wie SHA-256 schwächt er nur wenig (Grover-Algorithmus), sie bleiben mit ausreichender Schlüssellänge sicher.

**Warum schon heute, obwohl es den Quantencomputer noch nicht gibt?**

- **„Harvest now, decrypt later“:** Wer heute verschlüsselten Verkehr mitschneidet und speichert, kann ihn entschlüsseln, sobald ein Quantencomputer verfügbar ist. Gefährdet ist alles, was über Jahre vertraulich bleiben muss: Personal- und Gesundheitsdaten, Geschäftsgeheimnisse, Zugangsdaten und nicht zuletzt **Schwachstellenberichte**. Ein Greenbone-Bericht ist eine Landkarte der offenen Lücken eines Netzes.
- **Umstellungen dauern Jahre:** Inventar, Tests, Hardware, Partner und Lieferanten. Wer erst anfängt, wenn der Quantencomputer da ist, ist zu spät.
- **Die Standards sind da:** NIST hat im August 2024 die ersten Post-Quanten-Standards veröffentlicht, **FIPS 203 (ML-KEM)** für den Schlüsselaustausch und **FIPS 204 (ML-DSA)** für Signaturen.
- **Die Vorgaben auch:** Nach der EU-Roadmap vom Juni 2025 sollen die Mitgliedstaaten bis Ende 2026 mit dem Umstieg beginnen, Hochrisiko-Systeme und kritische Infrastruktur sollen bis spätestens Ende 2030 umgestellt sein, möglichst viele weitere Systeme bis 2035. Das BSI empfiehlt einen zügigen Umstieg und hybride Verfahren.

**Hybrid = klassisch + Post-Quanten.** `X25519MLKEM768` kombiniert das bewährte X25519 mit ML-KEM-768. Ein Angreifer muss **beide** Verfahren brechen, um an den Sitzungsschlüssel zu kommen. Hybrid ist damit nie schwächer als heute und schützt zusätzlich gegen den Quantencomputer. Deshalb setzen Browser, OpenSSL, OpenSSH und das BSI auf hybride Verfahren.

**Was heute schon geht** (Stand Dez. 2026):

| Bereich | Verfahren | Voraussetzung |
|---|---|---|
| HTTPS (TLS 1.3) | `X25519MLKEM768` | Server mit OpenSSL ab 3.5 (z. B. der nginx im Greenbone-Stack), aktuelle Browser (Chrome, Edge, Firefox, Safari) |
| SSH | `mlkem768x25519-sha256` | OpenSSH ab 9.9 auf beiden Seiten, seit OpenSSH 10.0 Standard (Tag 1) |
| RHEL 9 systemweit | Kryptorichtlinie `DEFAULT:PQ` | aktuelles RHEL 9 (getestet mit Rocky Linux 9.9) |
| Zertifikate, Signaturen | ML-DSA | noch nicht in der öffentlichen Web-PKI, Zertifikate bleiben vorerst klassisch (RSA/ECDSA) |

Damit ist der wichtigste Teil, der **Schlüsselaustausch**, heute schon quantensicher machbar. Signaturen kann ein Angreifer nur im Moment des Verbindungsaufbaus fälschen, nicht nachträglich. Sie sind deshalb weniger dringend.

**In Produktivumgebungen einsetzen – wo immer möglich:**

1. **Inventar:** Welche Systeme sprechen TLS, SSH oder VPN, mit welcher Software in welcher Version? Greenbone hilft dabei, seine Berichte listen die angebotenen TLS-Versionen und Verschlüsselungsverfahren auf.
2. **Priorisieren:** Zuerst Systeme mit langlebig vertraulichen Daten und alles, was aus dem Internet erreichbar ist.
3. **Hybrid einschalten, wo die Software es kann:** Webserver und Reverse-Proxys mit OpenSSL ab 3.5, SSH, auf RHEL die Kryptorichtlinie `DEFAULT:PQ`.
4. **Kompatibilität testen:** Der hybride ClientHello ist größer (ML-KEM-768 bringt gut 1 KB mit) und passt nicht mehr in ein einzelnes Paket. Alte Clients, Firewalls oder Load-Balancer können daran scheitern. Übergangsweise den klassischen Rückfall erlauben (`X25519MLKEM768:X25519`) und beobachten, wie viele Verbindungen schon hybrid laufen. Erst dann streng schalten.
5. **Krypto-Agilität:** Verfahren zentral einstellbar halten (Kryptorichtlinien, Konfigurationsdateien), nicht fest im Code. Der nächste Wechsel kommt bestimmt.
6. **Wo es noch nicht geht:** dokumentieren, beim Hersteller nachfragen und bis dahin anders absichern, zum Beispiel durch Segmentierung oder einen vorgeschalteten Tunnel.

**Im Labor** schalten wir die Oberfläche gleich **streng**: nur TLS 1.3, nur `X25519MLKEM768`. Das geht, weil wir alle Clients kennen (Browser am Arbeitsplatz, `curl` und `openssl` auf der VM).

---

## Hands-on 1 – Vorbereitung

**Teil A – einmalig als Administrator (mit sudo).** Das erledigt in der Praxis der Admin der Maschine, danach braucht der Betrieb kein sudo mehr.

```bash
# 1. Compose-Plugin aus der Docker-Paketquelle (KEINE Docker-Engine!)
sudo dnf -y install dnf-plugins-core
sudo dnf config-manager --add-repo https://download.docker.com/linux/rhel/docker-ce.repo
sudo dnf -y install docker-compose-plugin
rpm -q docker-ce || echo "gut so: keine Docker-Engine installiert"

# 2. Benutzerdienste laufen auch ohne Anmeldung und nach dem Booten ("linger")
sudo loginctl enable-linger schulung
loginctl show-user schulung -p Linger               # Linger=yes

# 3. Benutzer dürfen Ports ab 443 öffnen (nginx im Greenbone-Stack lauscht auf 443)
echo 'net.ipv4.ip_unprivileged_port_start=443' | sudo tee /etc/sysctl.d/90-greenbone-rootless.conf
sudo sysctl --system >/dev/null
sysctl net.ipv4.ip_unprivileged_port_start          # 443

# 4. Platz im Home-Verzeichnis? (mind. 60 GB frei, Images + Feed landen dort)
df -h /home
grep schulung /etc/subuid /etc/subgid               # UID-Bereich für den Benutzer vorhanden

# 5. Kryptorichtlinie mit Post-Quanten-Verfahren (siehe Theorie). Ohne sie können curl und
#    openssl auf der VM die streng eingestellte Greenbone-Oberfläche nicht mehr erreichen.
sudo update-crypto-policies --set DEFAULT:PQ
update-crypto-policies --show                      # DEFAULT:PQ
sudo systemctl restart sshd                        # SSH bietet jetzt mlkem768x25519-sha256 an (Tag 1)
```

> Ohne Schritt 3 bricht `up` bei nginx ab mit „rootlessport cannot expose privileged port 443“. Die Einstellung erlaubt **allen** Benutzern Ports ab 443. Auf einer Laborkiste ist das in Ordnung, auf einem gemeinsam genutzten Server muss man es abwägen (Alternative: nginx auf 8443 umlegen, siehe Hands-on 6).

**Teil B – ab hier als Benutzer `schulung`, ohne sudo:**

```bash
# 6. Podman-API-Socket des Benutzers aktivieren
systemctl --user enable --now podman.socket
ls -l $XDG_RUNTIME_DIR/podman/podman.sock            # /run/user/1000/podman/podman.sock
curl -s --unix-socket $XDG_RUNTIME_DIR/podman/podman.sock http://d/_ping ; echo     # OK
podman info --format '{{.Host.Security.Rootless}} {{.Host.RootlessNetworkCmd}} {{.Store.GraphRoot}}'
#   true pasta /home/schulung/.local/share/containers/storage

# 7. Welcher Provider wird verwendet?
podman compose version
#   >>>> Executing external compose provider "/usr/libexec/docker/cli-plugins/docker-compose" <<<<
#   Docker Compose version v5.x

# 8. Ressourcen prüfen (mind. 4 CPU / 8 GB)
nproc ; free -h

# 9. Arbeitsverzeichnis im eigenen Home
mkdir -p ~/greenbone && cd ~/greenbone
curl -f -L -o compose.yaml https://greenbone.github.io/docs/latest/_static/compose.yaml

# 10. Ergänzung: Oberfläche nur mit TLS 1.3 und Post-Quanten-Schlüsselaustausch
cp ~/material/greenbone/compose.tls-pq.yaml ~/greenbone/
less ~/greenbone/compose.tls-pq.yaml
```

Alias für diesen Tag (in `~/.bashrc`), mit **beiden** Compose-Dateien:

```bash
alias gb='podman compose -p greenbone-community-edition -f ~/greenbone/compose.yaml -f ~/greenbone/compose.tls-pq.yaml'
```

### Was `compose.tls-pq.yaml` macht

Die offizielle `compose.yaml` bleibt unverändert. Die zweite Datei ergänzt sie, Compose führt beide zusammen (wie die `compose.patch.yaml` beim Ziel an Tag 7):

```
gvm-config  ──schreibt──►  nginx_config_vol: default.conf, headers.conf
nginx-tls-pq ──schreibt──► nginx_config_vol: tls-pq.conf      (startet nach gvm-config)
nginx        ──liest alle *.conf──► HTTPS auf 443 nur mit:
                                     ssl_protocols  TLSv1.3;
                                     ssl_ecdh_curve X25519MLKEM768;
```

- `ssl_protocols TLSv1.3` lehnt TLS 1.2 und älter ab.
- `ssl_ecdh_curve X25519MLKEM768` erlaubt als Schlüsselaustausch **nur** das hybride Verfahren. Ein Client, der nur klassisch (z. B. X25519) kann, bekommt einen Handshake-Fehler.
- Warum ein eigener Dienst und keine eingehängte Datei? Das Verzeichnis `/etc/nginx/conf.d` ist im nginx-Container ein schreibgeschütztes Volume, dort lässt sich keine zusätzliche Datei einhängen (Fehler „read-only file system“). Der kleine Dienst `nginx-tls-pq` legt die Datei deshalb vor dem Start von nginx direkt in das Volume. Das wiederholt er bei jedem `up`.
- Möglich macht das der nginx im Greenbone-Image: Er ist mit **OpenSSL 3.5** gebaut, das ML-KEM beherrscht (`gb exec nginx nginx -V 2>&1 | grep OpenSSL`).

> Die Hinweiszeile „Executing external compose provider …“ kann man in `~/.config/containers/containers.conf` unter `[engine]` mit `compose_warning_logs = false` abschalten.

> **Merke:** Ab jetzt **nie** `sudo podman` für Greenbone. Mit sudo landet man in der root-Welt, und dort gibt es diesen Stack nicht („Zwei Schränke“, Tag 5).

## Hands-on 2 – Images ziehen und Stack starten

**Erst ziehen, dann starten.** Die Feed-Images sind groß (Vulnerability-Tests ~3 GB, SCAP ~1,8 GB, gesamt rund 9 GB). Bricht ein Download ab, wiederholt man nur `pull`.

```bash
gb pull
podman images --format 'table {{.Repository}}\t{{.Tag}}\t{{.Size}}' | sed 's#registry.community.greenbone.net/community/##'
gb up -d
gb ps -a --format 'table {{.Service}}\t{{.Status}}'
podman ps -a --format 'table {{.Names}}\t{{.Status}}' | sed 's/greenbone-community-edition-//'   # zeigt zusätzlich (healthy)
```

> `gb ps` zeigt unter Podman **keinen** Health-Status an (die Podman-API liefert ihn nicht im Docker-Format). Den sieht man mit `podman ps` oder `podman inspect <container> --format '{{.State.Health.Status}}'`.

**Erwartetes Ergebnis nach 1–2 Minuten (Ansicht `podman ps -a`):**

| Zustand | Dienste |
|---|---|
| `Up … (healthy)` | vulnerability-tests, notus-data, scap-data, cert-bund-data, dfn-cert-data, data-objects, report-formats, gsa |
| `Up` | redis-server, pg-gvm, gvmd, gsad, nginx, ospd-openvas, openvasd, openvas |
| `Exited (0)` (Einmal-Jobs, korrekt) | gpg-data, gvm-config, nginx-tls-pq, configure-openvas, pg-gvm-migrator, gvm-tools |

```bash
gb logs -f ospd-openvas    # "Loading VTs …"  →  "Finished loading VTs. The VT cache has been updated …"
gb logs -f gvmd            # danach: Übernahme von NVTs, SCAP- und CERT-Daten in PostgreSQL (dauert am längsten)
```

> **Healthchecks unter Podman** werden von **systemd-Timern** ausgeführt, je Container mit Healthcheck einer, benannt nach der Container-ID (rootless als Benutzer-Timer: `systemctl --user list-timers --all | grep -E '[0-9a-f]{64}'`). Ohne systemd (z. B. Podman in einem Container) bleiben Container auf „starting“ hängen und abhängige Dienste starten nie.

## Hands-on 3 – Fehlerbild „gvmd startet nicht“ (geführte Diagnose)

Ziel: Fehlersuche an einem echten Fall üben. Der Trainer baut den Fehler nach, indem er den Stack mit dem anderen Provider startet:

```bash
gb down                                               # Container weg, Volumes bleiben (noch)
sudo dnf -y install podman-compose                    # EPEL ist seit Tag 5 aktiv (Paket installieren braucht sudo)
podman volume rm greenbone-community-edition_gvmd_socket_vol
cd ~/greenbone
PODMAN_COMPOSE_PROVIDER=podman-compose podman compose -p greenbone-community-edition -f compose.yaml up -d
#   … Error: unable to start container …: starting some containers: internal libpod error
```

Aufgabe für den TN mit den Werkzeugen der letzten Tage:

```bash
podman ps -a --format 'table {{.Names}}\t{{.Status}}' | grep -v 'Exited (0)'
#   …gvmd_1   Exited (1)   ← Problem! (Die Oberfläche lädt trotzdem, nur der Login scheitert.)
podman logs greenbone-community-edition_gvmd_1 | tail -5
#   CRITICAL … Could not write PID file at /run/gvmd/gvmd.pid
#   Starting gvmd failed
podman run --rm --entrypoint id registry.community.greenbone.net/community/gvmd:stable gvmd
#   uid=1001(gvmd)
M=$(podman volume inspect greenbone-community-edition_gvmd_socket_vol --format '{{.Mountpoint}}')
podman unshare ls -lnd $M      # 0 0       ← im Container gehört das Verzeichnis root, gvmd (1001) darf nicht schreiben
ls -lnd $M                     # 1000 1000 ← auf dem Host ist "root im Container" der Benutzer schulung selbst
podman inspect greenbone-community-edition_gvmd_1 --format '{{.HostConfig.RestartPolicy.Name}}'
#   no                         ← deploy.restart_policy wurde nicht übernommen, daher kein Neustart
```

**Ursachen:**

1. Ein Volume übernimmt Besitzer und Rechte vom **ersten** Container, der es einhängt. podman-compose startet die Container hier in einem Pod fast gleichzeitig, dadurch hängt ein anderer Dienst `gvmd_socket_vol` zuerst ein und das Volume gehört root (im Container).
2. podman-compose übernimmt `deploy.restart_policy` nicht. `gvmd` wird also nach dem Fehler nicht neu gestartet.

**Lösung:** zurück zum empfohlenen Provider, mit frischem Volume:

```bash
PODMAN_COMPOSE_PROVIDER=podman-compose podman compose -p greenbone-community-edition -f compose.yaml down
podman pod rm -f pod_greenbone-community-edition 2>/dev/null
podman volume rm greenbone-community-edition_gvmd_socket_vol
gb up -d                                     # wieder mit docker-compose
gb ps --format 'table {{.Service}}\t{{.Status}}' | grep gvmd
podman unshare ls -lnd $(podman volume inspect greenbone-community-edition_gvmd_socket_vol --format '{{.Mountpoint}}')   # 1001 1001
sudo dnf -y remove podman-compose            # damit nicht versehentlich der falsche Provider greift
```

> Lehre: **Logs → Benutzer im Image → Rechte am Volume → Restart-Policy.** Diese Reihenfolge funktioniert bei fast allen „Container startet nicht“-Fehlern.

*(Falls die Zeit knapp ist: Hands-on 3 nur am Whiteboard besprechen und die Diagnosebefehle am laufenden, gesunden Stack zeigen.)*

## Hands-on 4 – Überblick behalten

```bash
bash ~/material/scripts/container-uebersicht.sh greenbone
podman ps --format 'table {{.Names}}\t{{.Status}}' --filter label=com.docker.compose.project=greenbone-community-edition
podman ps -a --filter status=exited --format '{{.Names}} {{.Status}}'
podman stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}' | sort -k3 -h | tail -8
podman volume ls --filter name=greenbone
podman system df                              # Images ~9 GB, Volumes ~25 GB – alles unter /home/schulung
```

**Cockpit** (`https://192.168.56.20:9090` → *Podman containers*): Als `schulung` anmelden. Die Greenbone-Container erscheinen als **Benutzer-Container**, mit Logs und einer Konsole für jeden Container.

**Aufgabe 4.1:** Welche drei Container brauchen am meisten RAM? (Typisch: redis-server mit den VTs, gvmd/pg-gvm während der Feed-Übernahme, ospd-openvas.) Was folgt daraus für die VM-Größe?

**Aufgabe 4.2:** Öffne eine Shell
- im `gvmd`-Container als Benutzer `gvmd` und zeige `gvmd --version`
- im `pg-gvm`-Container als Benutzer `postgres` und liste die Datenbanken (`psql -l`)
- im `redis-server`-Container: Gibt es eine Shell? Welche?

## Theorie – Wie die Greenbone-Container miteinander reden (25 min)

Der Stack besteht aus rund 20 Containern. Jeder macht genau eine Sache, und erst zusammen ergeben sie einen Schwachstellenscanner. Dabei nutzen sie **drei verschiedene Wege**, miteinander zu reden:

| Weg | Bild | Wie es technisch funktioniert | Wer nutzt ihn? |
|---|---|---|---|
| **Unix-Socket** in einem gemeinsamen Volume | **Briefkasten** | Ein Dienst legt eine Socket-Datei an (`ls -l` zeigt ein `s` vorne). Das Volume ist in zwei Containern eingehängt, beide sehen **dieselbe Datei**. Wer schreiben darf, kann über diese Datei mit dem Dienst sprechen, ganz ohne IP-Adresse und Port. | gsad → gvmd, gvmd → PostgreSQL, gvmd → ospd-openvas, openvas → redis |
| **Netz** mit DNS-Namen | **Telefon** | Alle Container hängen im Compose-Netz `greenbone-community-edition_default` (10.89.0.0/24). Der eingebaute DNS-Dienst (Podman: `aardvark-dns`, Docker: `127.0.0.11`) übersetzt Servicenamen wie `gsad` in die aktuelle IP. | nginx → gsad (HTTP, Port 9392), openvas → openvasd (HTTP, Port 80) |
| **Gemeinsames Volume** mit Dateien | **Schwarzes Brett** | Ein Container schreibt Dateien in ein Volume, ein anderer liest sie. Keine Verbindung, kein Protokoll, nur Dateien. | Feed-Container → gvmd und ospd-openvas, gsa → nginx |

Dazu kommen **zwei Wege nach draußen**: der Browser **herein** zu nginx (`rootlessport` lauscht auf `127.0.0.1:443`, erreichbar per SSH-Tunnel) und der Scanner **hinaus** zum Ziel (über **pasta**, das Ziel sieht die IP von VM2).

### Das Gesamtbild

```
  Laptop: Browser https://127.0.0.1:8443
        │  SSH-Tunnel (Tag 4)
════════╪═══════════════════════  VM2 lab-podman  ══════════════════════════════════════════
        ▼  127.0.0.1:443 ──rootlessport──►
   ┌─────────┐        Dateien      ┌─────┐
   │  nginx  │◄─── gsa_data_vol ───│ gsa │   (bringt die Web-Oberfläche als HTML/JS-Dateien mit)
   └────┬────┘                     └─────┘
        │ ☎ HTTP  gsad:9392
        ▼
   ┌─────────┐
   │  gsad   │   übersetzt Klicks im Browser in GMP-Befehle
   └────┬────┘
        │ ✉ GMP (XML)   /run/gvmd/gvmd.sock                     (Volume gvmd_socket_vol)
        ▼
   ┌─────────┐  ✉ SQL  /var/run/postgresql   ┌────────┐
   │  gvmd   │──────────────────────────────►│ pg-gvm │  Aufgaben, Ziele, Berichte
   └────┬────┘        (psql_socket_vol)      └────────┘
        │ ▲ Dateien: scap_data_vol, cert_data_vol, data_objects_vol ◄── Feed-Container
        │ ✉ OSP (XML)   /run/ospd/ospd-openvas.sock             (Volume ospd_openvas_socket_vol)
        ▼
   ┌────────────────────────────────┐  ✉ /run/redis/redis.sock  ┌──────────────┐
   │ ospd-openvas                   │──────────────────────────►│ redis-server │
   │   └─ startet den Prozess       │      (redis_socket_vol)   └──────────────┘
   │      openvas = der Scanner     │
   └───┬──────────────────────┬─────┘
       │ ▲ Dateien: vt_data_vol (NVTs) ◄── vulnerability-tests
       │                      │ ☎ HTTP  openvasd:80   ┌──────────┐
       │                      └──────────────────────►│ openvasd │◄── notus_data_vol ◄── notus-data
       │                                              └──────────┘
       │ Pakete an 192.168.56.10 ──pasta──►
═══════╪════════════════════════════════════════════════════════════════════════════════════
       ▼
  VM1 lab-docker: sieht als Absender 192.168.56.20
```

### Ein Scan von Anfang bis Ende

1. Du klickst in der Oberfläche auf **Start**. Der Browser schickt eine HTTPS-Anfrage durch den SSH-Tunnel an `127.0.0.1:443` auf VM2. Dort lauscht der Benutzerprozess **rootlessport** und reicht die Verbindung in den Netz-Namespace des Benutzers an den nginx-Container weiter.
2. **nginx** liefert die Oberfläche selbst als Dateien aus (aus `gsa_data_vol`). Alles unter `/gmp`, `/login` und `/logout` reicht nginx per HTTP an **`gsad:9392`** weiter. Den Namen `gsad` löst der DNS-Dienst des Compose-Netzes auf.
3. **gsad** übersetzt die Anfrage in einen GMP-Befehl, hier `<start_task task_id="…"/>`, und schreibt ihn in den Socket **`/run/gvmd/gvmd.sock`**.
4. **gvmd** ist das Gehirn. Er liest Aufgabe, Ziel und Portliste aus **PostgreSQL** (über den Socket in `/var/run/postgresql`) und schickt per **OSP** den Befehl `<start_scan>` an **`/run/ospd/ospd-openvas.sock`**.
5. **ospd-openvas** startet im **selben Container** den Prozess **`openvas`**, den eigentlichen Scanner. openvas liest die Prüfroutinen (NVTs) als Dateien aus `vt_data_vol` und führt seine Arbeitsdaten („Wissensbasis“) in **redis** über `/run/redis/redis.sock`.
6. openvas schickt Pakete an das Ziel. Sie verlassen den Container über die Bridge im Netz-Namespace des Benutzers und gehen über **pasta** hinaus: pasta baut die Verbindung als normaler Prozess von VM2 aus auf, das Ziel sieht deshalb die IP von VM2 und nie die Container-IP. Darum braucht ospd-openvas die Rechte `NET_RAW` und `NET_ADMIN` (siehe `compose.yaml`).
7. Für Prüfungen anhand installierter Paketversionen (Notus, nur bei Scans mit Anmeldedaten) fragt openvas per HTTP **`openvasd:80`**.
8. Die Ergebnisse landen in redis. ospd-openvas sammelt sie ein, gvmd fragt regelmäßig per OSP nach (`<get_scans>`) und speichert sie in PostgreSQL.
9. Öffnest du den Bericht, läuft der Weg rückwärts: Browser → nginx → gsad → gvmd → PostgreSQL.

### Warum so viele Sockets und so wenige Ports?

- **Kein Port, keine Angriffsfläche:** Ein Unix-Socket ist nur im Dateisystem sichtbar. Von außen und aus dem Compose-Netz kommt niemand heran, der das Volume nicht eingehängt hat.
- **Dateirechte sind die Zugangskontrolle:** Wer den Socket öffnen darf, regeln Besitzer und Rechte der Datei. Das ist dieselbe Logik wie bei `chmod` an Tag 1.
- **Schnell:** Kein TCP, keine Prüfsummen, keine Umwege über die Bridge.
- **Nachteil:** Alle beteiligten Container müssen **auf demselben Host** laufen und das **Volume mit passenden Rechten** teilen. Genau das ging in Hands-on 3 schief: `gvmd_socket_vol` gehörte `root`, gvmd läuft als Benutzer `gvmd` (UID 1001) und konnte dort weder PID-Datei noch Socket anlegen.

**Merke:** In den Containern stehen unterschiedliche Benutzernamen vor derselben Datei (in gvmd `gvmd`, in ospd-openvas `ospd-openvas`). Für den Kernel zählt nur die **Nummer** (UID 1001). Namen kommen aus der `/etc/passwd` des jeweiligen Images. Rootless kommt eine zweite Übersetzung dazu: UID 1001 im Container ist auf dem Host UID **101000** (Bereich ab 100000 aus `/etc/subuid`, UID 0 im Container = `schulung` selbst).

---

## Hands-on 4b – Die Verbindungen nachweisen

Alles hier ist nur Lesen, am Stack ändert sich nichts. `gb` ist der Alias aus Hands-on 1.

**1. Die Briefkästen: vier Socket-Volumes**

```bash
podman volume ls --filter name=socket
gb exec -T gvmd ls -l /run/gvmd /run/ospd            # srw-rw-rw- … gvmd.sock, ospd-openvas.sock
gb exec -T gvmd ls -la /var/run/postgresql | grep PGSQL   # .s.PGSQL.5432 = Socket von PostgreSQL
gb exec -T ospd-openvas ls -l /run/redis              # redis.sock
```

Dieselbe Datei in zwei Containern: Die Inode-Nummer (erste Spalte) ist gleich, die Benutzernamen sind verschieden, die UID ist gleich.

```bash
gb exec -T gvmd         ls -li /run/ospd/ospd-openvas.sock
gb exec -T ospd-openvas ls -li /run/ospd/ospd-openvas.sock
gb exec -T ospd-openvas ls -ln /run/ospd/ospd-openvas.sock   # -n: Nummern statt Namen
M=$(podman volume inspect greenbone-community-edition_ospd_openvas_socket_vol --format '{{.Mountpoint}}')
ls -lnd $M                    # 101000 101000 – so sieht der Host die UID 1001
podman unshare ls -lnd $M     # 1001 1001     – Blick durch die Brille des Benutzer-Namespace
podman unshare cat /proc/self/uid_map
```

**2. Wer spricht mit welchem Socket?**

```bash
gb exec -T -u gvmd gvmd gvmd --get-scanners 2>/dev/null
#   08b69003-…  OpenVAS  /run/ospd/ospd-openvas.sock  0  OpenVAS Default   ← so findet gvmd den Scanner
gb exec -T -u gvmd gvmd psql -d gvmd -Atc 'select count(*) from nvts;'
#   Anzahl der NVTs, die gvmd kennt. psql spricht über den Socket mit dem Container pg-gvm.
gb exec -T redis-server redis-cli -s /run/redis/redis.sock ping       # PONG
gb exec -T redis-server redis-cli -s /run/redis/redis.sock info keyspace
#   db1, db2 … mit hunderttausenden Schlüsseln: die geladenen VTs. Darum braucht redis so viel RAM.
```

**3. Die Telefonleitungen: Netz und DNS**

```bash
gb exec -T nginx grep -A2 '^upstream' /etc/nginx/conf.d/default.conf   # server gsad:9392;
gb exec -T nginx getent hosts gsad                    # 10.89.0.x  gsad.dns.podman
gb exec -T nginx grep nameserver /etc/resolv.conf     # Gateway des Netzes = aardvark-dns
gb exec -T ospd-openvas cat /etc/openvas/openvas.conf # openvasd_server = http://openvasd:80
gb exec -T ospd-openvas bash -c 'timeout 3 bash -c "</dev/tcp/openvasd/80" && echo "openvasd:80 erreichbar"'
```

**4. Nur eine Haustür**

```bash
podman ps --format '{{.Names}}\t{{.Ports}}' | grep -- '->'
#   …-nginx-1   127.0.0.1:443->443/tcp, 127.0.0.1:9392->9392/tcp     ← nur nginx ist veröffentlicht
```

**Aufgabe 4b.1:** Zeichne das Gesamtbild aus dem Gedächtnis auf ein Blatt: alle Container mit Pfeilen, an jedem Pfeil Briefkasten ✉, Telefon ☎ oder Brett (Dateien). Vergleiche danach mit der Vorlage.

**Aufgabe 4b.2 (Gedankenexperiment, nicht ausführen):** Was fällt aus, wenn jeweils **einer** dieser Container steht: `nginx`, `gsad`, `gvmd`, `pg-gvm`, `ospd-openvas`, `redis-server`? Laufen bereits gestartete Scans weiter?

**Aufgabe 4b.3:** Warum kann man gvmd und ospd-openvas in dieser Compose-Datei **nicht** auf zwei verschiedene VMs verteilen, ohne etwas umzubauen?

## Hands-on 5 – Netzwerk unter rootless Podman

Rootless darf Podman im Host weder Bridges anlegen noch NAT-Regeln schreiben. Deshalb baut es dem Benutzer einen **eigenen Netz-Namespace** („rootless-netns“). Darin liegen Bridge, veth-Paare, NAT-Regeln und der DNS-Dienst, genau wie bei rootful. Nach außen verbindet **pasta** diesen Namespace mit dem Host, veröffentlichte Ports nimmt **rootlessport** auf dem Host an.

```
 Host VM2 (eth0, eth1 192.168.56.20)
   ├── rootlessport  lauscht auf 127.0.0.1:443 / 9392 ──┐
   └── pasta  (Benutzerprozess, öffnet Verbindungen     │
       │       nach draußen als normaler Prozess)       │
 ┌─────┴────── Netz-Namespace des Benutzers ────────────┴──────┐
 │  Bridge podman1 10.89.0.1  ── NAT-Regeln (netavark)          │
 │   ├─ veth ─ nginx 10.89.0.x     aardvark-dns auf 10.89.0.1   │
 │   ├─ veth ─ gsad, gvmd, pg-gvm, redis …                     │
 │   └─ veth ─ ospd-openvas (Scanner)                           │
 └──────────────────────────────────────────────────────────────┘
```

```bash
podman network ls
podman network inspect greenbone-community-edition_default | jq '.[0] | {name, driver, subnets, dns_enabled}'
ip -br addr | grep -E 'podman|veth' ; echo "(leer: im Host gibt es keine Bridge)"
podman unshare --rootless-netns ip -br addr | head    # hier sind Bridge und veth-Enden
podman unshare --rootless-netns nft list ruleset | grep -E 'dnat|masquerade' | head
#   ip daddr 127.0.0.1 tcp dport 443 … dnat to 10.89.0.x:443     ← nginx-Container
#   … masquerade                                                   ← ausgehend
sudo nft list ruleset | grep -ci netavark             # 0 – im Host selbst keine einzige Podman-Regel (nur Nachweis, sudo zum Lesen)
ps -eo comm,args | grep -E '^(pasta|rootlessport|aardvark)' | cut -c1-100
ss -tlnp | grep -E ':443|:9392'                       # users:(("rootlessport",…))
```

Vergleich mit Tag 4 (Docker) und rootful Podman:

| | Docker (VM1) | Podman rootful | Podman rootless (VM2) |
|---|---|---|---|
| Bridge und NAT-Regeln | im Host, von `dockerd` | im Host, von `netavark` | im **Netz-Namespace des Benutzers**, von `netavark` |
| DNS im Netz | `127.0.0.11` | `aardvark-dns` (Gateway-IP) | `aardvark-dns` (Gateway-IP, z. B. `10.89.0.1`) |
| Weg nach draußen | MASQUERADE im Host | MASQUERADE im Host | **pasta** (Benutzerprozess) |
| Veröffentlichte Ports | DNAT im Host | DNAT im Host | Prozess `rootlessport` bzw. `pasta` lauscht |
| firewalld | wird **umgangen** | wird **umgangen** | **gilt** |
| Ports < 1024 | ja | ja | nur mit `ip_unprivileged_port_start` |
| Absender-IP beim Ziel | IP der VM | IP der VM | IP der VM |

**Aufgabe 5.1 – firewalld und rootless Podman:** Gibt es die Docker-Falle aus Tag 4 auch hier? Starte testweise einen Container mit offenem Port und teste von VM1 aus:

```bash
podman run -d --name fwtest -p 8099:80 docker.io/library/nginx:1.27-alpine
ss -tlnp | grep 8099                       # lauscht: der Prozess pasta, kein DNAT
sudo firewall-cmd --list-ports             # 8099 nicht freigegeben
# auf VM1:  curl -s -m3 -o /dev/null -w '%{http_code}\n' http://192.168.56.20:8099   → ?
sudo firewall-cmd --add-port=8099/tcp      # nur zur Laufzeit freigeben
# auf VM1:  noch einmal                                                              → ?
sudo firewall-cmd --remove-port=8099/tcp
podman rm -f fwtest
```

Ergebnis notieren und mit Tag 4 vergleichen. Kernaussage: **Nie annehmen, sondern testen**, ob ein veröffentlichter Port von außen erreichbar ist.

### Erreicht der Scanner das Ziel?

```bash
SCANNER=$(podman ps --filter name=ospd-openvas --format '{{.Names}}')
podman exec -it $SCANNER bash
  timeout 3 bash -c '</dev/tcp/192.168.56.10/8080' && echo "Web offen"
  timeout 3 bash -c '</dev/tcp/192.168.56.10/6379' && echo "Redis offen"
  timeout 3 bash -c '</dev/tcp/192.168.56.10/22'   && echo "SSH offen"
  exit
```

Mitschnitt auf **VM1** während des Tests: Welche Absender-IP sieht das Ziel?

```bash
# VM1:
sudo tcpdump -ni any 'tcp port 8080 and tcp[tcpflags] & tcp-syn != 0'
#   192.168.56.20.xxxxx > 192.168.56.10.8080   ← die IP von VM2, nicht die Container-IP 10.89.0.x
```

### Grenzen des Scanners im rootless-Betrieb

Der Scanner baut für Alive-Tests und Portscans eigene Pakete über **Raw-Sockets** (darum `NET_RAW`/`NET_ADMIN` in `compose.yaml`). Rootless gehen diese Pakete nicht unverändert ins Labornetz: pasta nimmt sie entgegen und baut daraus normale Verbindungen bzw. Pings des Benutzers. Im Labor gemessen, aus dem Container `ospd-openvas` gegen VM1:

| Probe über Raw-Socket | Antwort rootless | Bewertung |
|---|---|---|
| ICMP-Echo an 192.168.56.10 | Echo-Reply | korrekt |
| SYN an offenen Port (8080) | SYN-ACK | korrekt |
| SYN an geschlossenen Port (8081) | RST | korrekt |
| ICMP-Echo an nicht vergebene IP (192.168.56.99) | keine Antwort | korrekt |
| SYN an **nicht vergebene IP** (192.168.56.99) | **RST** | **falsch**: pasta meldet „Port zu“, obwohl es den Host gar nicht gibt |

**Folge für die Praxis:**

- Für **ein bekanntes Ziel** (unser Labor: 192.168.56.10) sind die Ergebnisse brauchbar: offene und geschlossene Ports stimmen.
- Beim Scan **ganzer Netzbereiche** würde ein Alive-Test über TCP Hosts als „lebend“ melden, die es nicht gibt. Deshalb als Alive-Test **„ICMP Ping“** wählen (Tag 7) und Bereiche nicht mit TCP-Alive-Tests scannen.
- Wer ganze Netze professionell scannt, betreibt den Scanner rootful oder auf einer eigenen Maschine. Rootless ist der sichere Weg für Labor, Einzelziele und Lernumgebungen.

## Hands-on 6 – Zugriff, Passwort, Feed-Status

```bash
gb exec -u gvmd gvmd gvmd --user=admin --new-password='Labor-Greenbone-2026!'
gb exec -u gvmd gvmd gvmd --get-users
curl -sI http://127.0.0.1:9392/ | grep -i location      # → https://127.0.0.1:443/
curl -skI https://127.0.0.1/ | head -1                   # HTTP/1.1 200 OK
```

Vom Arbeitsplatz:

```powershell
ssh -L 8443:127.0.0.1:443 schulung@192.168.56.20
```

Browser: **https://127.0.0.1:8443** → Zertifikatswarnung bestätigen → `admin` / Passwort.

### Kontrolle: TLS 1.3 und Post-Quanten-Schlüsselaustausch

Auf **VM2** (Kryptorichtlinie `DEFAULT:PQ` aus Hands-on 1):

```bash
gb exec -T nginx nginx -T 2>/dev/null | grep -E 'ssl_protocols|ssl_ecdh_curve'
#   ssl_protocols TLSv1.3;
#   ssl_ecdh_curve X25519MLKEM768;
openssl s_client -connect 127.0.0.1:443 </dev/null 2>&1 | grep -E 'Protocol version|Negotiated TLS1.3 group'
#   Negotiated TLS1.3 group: X25519MLKEM768          ← hybrid, quantensicherer Schlüsselaustausch
openssl s_client -connect 127.0.0.1:443 -tls1_2 </dev/null 2>&1 | grep -o 'alert protocol version'
#   alert protocol version                            ← TLS 1.2 abgelehnt
openssl s_client -connect 127.0.0.1:443 -groups X25519 </dev/null 2>&1 | grep -o 'alert handshake failure'
#   alert handshake failure                           ← rein klassischer Austausch abgelehnt
```

Im **Browser** am Arbeitsplatz: Entwicklertools (`F12`) → Reiter *Security* bzw. *Privacy and security* (Chrome/Edge) zeigt unter *Connection* das Protokoll `TLS 1.3` und den Schlüsselaustausch `X25519MLKEM768`. Lädt die Seite gar nicht („ERR_SSL_VERSION_OR_CIPHER_MISMATCH“ o. ä.), ist der Browser zu alt.

> **Getestet (Dez. 2026)** auf VM2 über den SSH-Tunnel: Chromium 143 und Firefox 144 laden die Oberfläche (Chromium meldet `TLS 1.3`, `X25519MLKEM768`), Login funktioniert. Ohne ML-KEM scheitern dagegen ein `curl` mit OpenSSL 3.0 (z. B. Debian 12) und die WebKit-Engine unter Linux mit einem Handshake-Fehler. Genau das ist gewollt, und genau das muss man vor dem strengen Schalten in der Produktion prüfen. Auch Werkzeuge wie `curl` unter Windows oder ältere Skripte und Monitoring-Agenten gehören auf diese Liste.

> **Falle:** Steht die Kryptorichtlinie der VM noch auf `DEFAULT`, scheitern `curl` und `openssl` auf der VM mit „handshake failure“, die Oberfläche wirkt kaputt. `update-crypto-policies --show` prüfen. Getestet auf Rocky Linux 9.9: mit `DEFAULT` schlägt `curl` fehl, mit `DEFAULT:PQ` antwortet die Oberfläche mit 200.

**Aufgabe 6.1:** Erlaube übergangsweise den klassischen Rückfall (in `compose.tls-pq.yaml`: `ssl_ecdh_curve X25519MLKEM768:X25519;`), starte mit `gb up -d` neu (Compose startet nginx dabei automatisch neu) und prüfe: Was handelt ein moderner Client aus, was ein Client mit `-groups X25519`? Tipp: Ein klassischer Austausch erscheint in der `openssl`-Ausgabe nicht als „Negotiated TLS1.3 group“, sondern als `Peer Temp Key: X25519`. Danach wieder streng stellen. Diskutieren: Wann ist der Rückfall in der Produktion sinnvoll, wann nicht?

**Feed-Status prüfen:** *Administration → Feed Status*. Alle vier Feeds (NVT, SCAP, CERT, GVMD_DATA) müssen den Status **Current** haben. Kontrolle auf der Kommandozeile:

```bash
gb logs ospd-openvas | grep -E 'Finished loading VTs'
gb logs gvmd | grep -iE 'update_nvt_cache|Updating|finished' | tail -10
```

Erst wenn alles „Current“ ist, sind unter *Configuration → Scan Configs* „Full and fast“ & Co. mit Tausenden NVTs gefüllt und unter *Port Lists* die Standardlisten vorhanden.

**Option (nur Labor!):** Oberfläche direkt im Labornetz statt per Tunnel. In `~/greenbone/compose.override.yaml`:

```yaml
services:
  nginx:
    ports: !override
      - 192.168.56.20:443:443
```

`gb` muss dann zusätzlich `-f ~/greenbone/compose.override.yaml` bekommen. Danach `gb up -d nginx`. Rootless reicht das nicht: firewalld gilt, also zusätzlich `sudo firewall-cmd --add-service=https`. Diskutieren: Warum ist der Tunnel die bessere Lösung?

> **Ohne die sysctl-Einstellung aus Hands-on 1:** Mit `ports: !override` und `- 127.0.0.1:8443:443` lauscht nginx auf 8443, dafür braucht es keine Admin-Änderung. Der Tunnel lautet dann `ssh -L 8443:127.0.0.1:8443 …`.

## Hands-on 7 – Autostart, Neustarttest, Sicherung

Podman hat keinen Daemon, der nach einem Reboot Container wieder startet. Rootless übernimmt das ein **systemd-Benutzerdienst**: Er führt beim Booten `podman compose up -d` aus und stellt damit den kompletten Soll-Zustand her (Vorlage `material/greenbone/greenbone-compose.service`). Damit der Dienst ohne Anmeldung startet, braucht es `linger` (Hands-on 1, Schritt 2).

```bash
mkdir -p ~/.config/systemd/user
cp ~/material/greenbone/greenbone-compose.service ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable greenbone-compose.service
systemctl --user is-enabled podman.socket         # enabled (aus Hands-on 1)
sudo reboot                                       # Neustart selbst braucht sudo
# nach dem Neustart (ca. 2 Minuten warten), wieder als schulung:
systemctl --user status greenbone-compose.service --no-pager
journalctl --user -u greenbone-compose -b --no-pager | tail -5
podman ps -a --format '{{.Names}} {{.Status}}' | sed 's/greenbone-community-edition-//' | sort   # alles Up, Daten-Container (healthy)
curl -skI https://127.0.0.1/ | head -1                                                            # HTTP/1.1 200 OK
```

> **Typische Falle:** Der Dienst läuft nach dem Neustart nicht? `loginctl show-user schulung -p Linger` prüfen. Ohne Linger startet der Benutzer-systemd erst, wenn sich `schulung` anmeldet, und beendet sich beim Abmelden wieder.

**Sicherung** der wichtigsten Daten (Datenbank mit Zielen, Aufgaben, Berichten):

```bash
gb exec -T -u postgres pg-gvm pg_dump -Fc gvmd > ~/gvmd-$(date +%F).dump
ls -lh ~/gvmd-*.dump
```

Alternativ ganze Volumes: `podman volume export greenbone-community-edition_psql_data_vol > psql.tar` (nur bei gestopptem Stack konsistent).

## Weiterlesen

Öffentliche Quellen zum Vertiefen (DE = Deutsch, EN = Englisch):

- [Greenbone: Architektur](https://greenbone.github.io/docs/latest/architecture.html) (EN): die Komponenten gvmd, ospd-openvas, openvas, gsad und ihr Zusammenspiel, passend zu „Wie die Greenbone-Container miteinander reden“
- [Greenbone: Workflows mit Containern](https://greenbone.github.io/docs/latest/22.4/container/workflows.html) (EN): Feed-Update, Passwort, gvm-tools, Upgrade
- [GMP-Referenz](https://docs.greenbone.net/API/GMP/gmp-22.7.html) (EN): alle Befehle, die gsad und gvm-tools an gvmd schicken
- [OSP-Referenz](https://docs.greenbone.net/API/OSP/osp-22.4.html) (EN): das Protokoll zwischen gvmd und ospd-openvas
- [Unix-Domain-Sockets (`unix(7)`)](https://man7.org/linux/man-pages/man7/unix.7.html) (EN): wie Sockets im Dateisystem funktionieren, Rechte inklusive
- [`podman compose`](https://docs.podman.io/en/latest/markdown/podman-compose.1.html) (EN): wie der Compose-Provider gewählt wird
- [Compose-Spezifikation](https://compose-spec.io/) (EN): `depends_on`, `condition`, `deploy.restart_policy` im Detail
- [systemd.timer](https://www.freedesktop.org/software/systemd/man/latest/systemd.timer.html) (EN): `OnCalendar`, `Persistent`, für den Feed-Timer an Tag 7
- [BSI: Quantentechnologien und quantensichere Kryptografie](https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Quantentechnologien-und-Post-Quanten-Kryptografie/quantentechnologien-und-quantensichere-kryptografie_node.html) (DE): Einschätzung und Empfehlungen des BSI, u. a. zum hybriden Einsatz
- [BSI-Broschüre „Kryptografie quantensicher gestalten“](https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Publikationen/Broschueren/Kryptografie-quantensicher-gestalten.pdf?__blob=publicationFile&v=6) (DE, PDF): Grundlagen, Entwicklungen, Empfehlungen für die Migration
- [BSI TR-02102](https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Standards-und-Zertifizierung/Technische-Richtlinien/TR-nach-Thema-sortiert/tr02102/tr02102_node.html) (DE/EN): Technische Richtlinie zu empfohlenen Verfahren und Schlüssellängen, inkl. TLS und SSH
- [NIST FIPS 203 (ML-KEM)](https://csrc.nist.gov/pubs/fips/203/final) und [FIPS 204 (ML-DSA)](https://csrc.nist.gov/pubs/fips/204/final) (EN): die Post-Quanten-Standards
- [EU: Post-Quanten-Kryptografie](https://digital-strategy.ec.europa.eu/de/policies/post-quantum-cryptography) (DE) und [EU-Roadmap zur Umstellung](https://digital-strategy.ec.europa.eu/en/library/coordinated-implementation-roadmap-transition-post-quantum-cryptography) (EN): Zeitplan 2026/2030/2035
- [nginx: ngx_http_ssl_module](https://nginx.org/en/docs/http/ngx_http_ssl_module.html) (EN): `ssl_protocols`, `ssl_ecdh_curve` und weitere TLS-Einstellungen
- [OpenSSH: Post-Quantum Cryptography](https://www.openssh.org/pq.html) (EN): warum OpenSSH auf hybriden Schlüsselaustausch setzt

## Kontrollfragen Tag 6

1. Was passiert technisch, wenn du `podman compose up -d` aufrufst? Welche Rolle spielt der Socket `podman.socket` des Benutzers?
2. Warum verwenden wir `docker-compose` als Provider, obwohl keine Docker-Engine installiert ist?
3. `gvmd` startet nicht. Nenne die Diagnose-Schritte in sinnvoller Reihenfolge.
4. Woran erkennst du, dass der Feed vollständig geladen ist? (zwei Wege)
5. Welche Absender-IP sieht das Ziel bei einem Scan von VM2 aus, und welcher Prozess sorgt rootless dafür?
6. Wie sorgst du dafür, dass der rootless-Stack nach einem Reboot wieder läuft, obwohl sich niemand anmeldet?
7. Warum macht man den Snapshot heute erst **nach** dem Laden des Feeds?
8. Nenne die drei Wege, auf denen die Greenbone-Container miteinander reden, mit je einem Beispiel. Warum hat nur nginx einen veröffentlichten Port?
9. Welche drei Dinge muss der Admin einmalig vorbereiten, damit Greenbone rootless läuft, und warum?
10. Warum soll man rootless keine ganzen Netzbereiche mit einem TCP-Alive-Test scannen?
11. Was bedeutet „harvest now, decrypt later“, und warum ist der Schlüsselaustausch dringender als die Signaturen?
12. Was bewirken `ssl_protocols TLSv1.3` und `ssl_ecdh_curve X25519MLKEM768`, und wie weist du beides nach?

## Tagesabschluss

- Eselsbrücken zu Tag 6 wiederholen (Kapitel [Eselsbrücken](eselsbruecken.md))
- Feed-Status „Current“ für alle Feeds sicherstellen (notfalls bis zum Morgen laufen lassen)
- Tageslog, **Snapshot `t6-greenbone-podman`**
