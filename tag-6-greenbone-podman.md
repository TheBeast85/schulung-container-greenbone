# Tag 6 – Greenbone Community Edition auf Podman

**Schritt 4** · System: VM2 `lab-podman` (rootful Podman) · VM1 läuft als Ziel weiter

## Lernziele

- den Greenbone-Community-Stack mit **rootful Podman** betreiben
- erklären, wie `podman compose` funktioniert (Provider `docker-compose` bzw. `podman-compose`, Podman-API-Socket)
- einen typischen Start-Fehler (Volume-Rechte, Startreihenfolge) an den Logs erkennen und beheben
- den Stack von außen sicher erreichen (SSH-Tunnel), Admin-Passwort setzen, Feed-Status prüfen
- Autostart nach Reboot einrichten, Ressourcen und Container im Blick behalten
- erklären, wie die Greenbone-Container miteinander reden (Unix-Sockets, Netz mit DNS-Namen, gemeinsame Volumes) und es am laufenden Stack nachweisen
- Netzwerk und NAT unter Podman/netavark nachweisen und mit Docker vergleichen
- die Erreichbarkeit des Ziels auf VM1 aus dem Scanner-Container heraus prüfen

## Zeitplan

| Zeit | Block |
|---|---|
| 09:00 | Wiederholung Tag 5 (rootless vs. rootful, Quadlet) |
| 09:15 | Hands-on 1: Vorbereitung – Podman-Socket, Compose-Provider, Verzeichnis |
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
podman compose ──► docker-compose ──(Docker-API)──► /run/podman/podman.sock ──► Podman ──► Container
```

**Empfehlung für Greenbone:** `docker-compose` als Provider. Es setzt die Compose-Spezifikation vollständig um: Startreihenfolge mit `condition: service_healthy/service_completed_successfully`, `deploy.restart_policy` und Volume-Rechte. Mit `podman-compose` 1.5 (EPEL, Stand Dez. 2026) startet `gvmd` in diesem Stack nicht. Das zeigen wir in Hands-on 3 bewusst als Lernbeispiel.

Und warum **rootful** (siehe Tag 5)? Raw-Sockets und Capabilities für den Scanner, Port 443, und echtes Bridge-Netz mit NAT wie unter Docker.

---

## Hands-on 1 – Vorbereitung

```bash
# 1. Docker-Paketquelle NUR für das Compose-Plugin (keine Docker-Engine!)
sudo dnf -y install dnf-plugins-core
sudo dnf config-manager --add-repo https://download.docker.com/linux/rhel/docker-ce.repo
sudo dnf -y install docker-compose-plugin
rpm -q docker-ce || echo "gut so: keine Docker-Engine installiert"

# 2. Podman-API-Socket für root aktivieren
sudo systemctl enable --now podman.socket
sudo ls -l /run/podman/podman.sock
sudo curl -s --unix-socket /run/podman/podman.sock http://d/_ping ; echo     # OK

# 3. Welcher Provider wird verwendet?
sudo podman compose version
#   >>>> Executing external compose provider "/usr/libexec/docker/cli-plugins/docker-compose" <<<<
#   Docker Compose version v5.x

# 4. Ressourcen prüfen (mind. 4 CPU / 8 GB / 60 GB frei)
nproc ; free -h ; df -h /var/lib/containers 2>/dev/null || df -h /var

# 5. Arbeitsverzeichnis
sudo mkdir -p /opt/greenbone && cd /opt/greenbone
sudo curl -f -L -o compose.yaml https://greenbone.github.io/docs/latest/_static/compose.yaml
```

Alias für diesen Tag (in `~/.bashrc`):

```bash
alias gb='sudo podman compose -p greenbone-community-edition -f /opt/greenbone/compose.yaml'
```

> Die Hinweiszeile „Executing external compose provider …“ kann man in `/etc/containers/containers.conf` unter `[engine]` mit `compose_warning_logs = false` abschalten.

## Hands-on 2 – Images ziehen und Stack starten

**Erst ziehen, dann starten.** Die Feed-Images sind groß (Vulnerability-Tests ~3 GB, SCAP ~1,8 GB, gesamt rund 9 GB). Bricht ein Download ab, wiederholt man nur `pull`.

```bash
gb pull
sudo podman images --format 'table {{.Repository}}\t{{.Tag}}\t{{.Size}}' | sed 's#registry.community.greenbone.net/community/##'
gb up -d
gb ps -a --format 'table {{.Service}}\t{{.Status}}'
sudo podman ps -a --format 'table {{.Names}}\t{{.Status}}' | sed 's/greenbone-community-edition-//'   # zeigt zusätzlich (healthy)
```

> `gb ps` zeigt unter Podman **keinen** Health-Status an (die Podman-API liefert ihn nicht im Docker-Format). Den sieht man mit `sudo podman ps` oder `sudo podman inspect <container> --format '{{.State.Health.Status}}'`.

**Erwartetes Ergebnis nach 1–2 Minuten (Ansicht `sudo podman ps -a`):**

| Zustand | Dienste |
|---|---|
| `Up … (healthy)` | vulnerability-tests, notus-data, scap-data, cert-bund-data, dfn-cert-data, data-objects, report-formats, gsa |
| `Up` | redis-server, pg-gvm, gvmd, gsad, nginx, ospd-openvas, openvasd, openvas |
| `Exited (0)` (Einmal-Jobs, korrekt) | gpg-data, gvm-config, configure-openvas, pg-gvm-migrator, gvm-tools |

```bash
gb logs -f ospd-openvas    # "Loading VTs …"  →  "Finished loading VTs. The VT cache has been updated …"
gb logs -f gvmd            # danach: Übernahme von NVTs, SCAP- und CERT-Daten in PostgreSQL (dauert am längsten)
```

> **Healthchecks unter Podman** werden von **systemd-Timern** ausgeführt, je Container mit Healthcheck einer, benannt nach der Container-ID (`sudo systemctl list-timers --all | grep -E '[0-9a-f]{64}'`). Ohne systemd (z. B. Podman in einem Container) bleiben Container auf „starting“ hängen und abhängige Dienste starten nie.

## Hands-on 3 – Fehlerbild „gvmd startet nicht“ (geführte Diagnose)

Ziel: Fehlersuche an einem echten Fall üben. Der Trainer baut den Fehler nach, indem er den Stack mit dem anderen Provider startet:

```bash
gb down                                               # Container weg, Volumes bleiben (noch)
sudo dnf -y install podman-compose                    # EPEL ist seit Tag 5 aktiv
sudo podman volume rm greenbone-community-edition_gvmd_socket_vol
cd /opt/greenbone
sudo PODMAN_COMPOSE_PROVIDER=podman-compose podman compose -p greenbone-community-edition -f compose.yaml up -d
```

Aufgabe für den TN mit den Werkzeugen der letzten Tage:

```bash
sudo podman ps -a --format 'table {{.Names}}\t{{.Status}}' | grep -v 'Exited (0)'
#   …gvmd_1   Exited (1)   ← Problem!
sudo podman logs greenbone-community-edition_gvmd_1 | tail -5
#   CRITICAL … Could not write PID file at /run/gvmd/gvmd.pid
#   Starting gvmd failed
sudo podman run --rm --entrypoint id registry.community.greenbone.net/community/gvmd:stable gvmd
#   uid=1001(gvmd)
sudo ls -land $(sudo podman volume inspect greenbone-community-edition_gvmd_socket_vol --format '{{.Mountpoint}}')
#   drwxr-xr-x … 0 0 …   ← gehört root, gvmd (1001) darf nicht schreiben
sudo podman inspect greenbone-community-edition_gvmd_1 --format '{{.HostConfig.RestartPolicy.Name}}'
#   no / leer           ← deploy.restart_policy wurde nicht übernommen, daher kein Neustart
```

**Ursachen:**

1. Ein Volume übernimmt Besitzer und Rechte vom **ersten** Container, der es einhängt. podman-compose startet die Container hier in einem Pod fast gleichzeitig, dadurch hängt ein anderer Dienst `gvmd_socket_vol` zuerst ein und das Volume gehört root.
2. podman-compose übernimmt `deploy.restart_policy` nicht. `gvmd` wird also nach dem Fehler nicht neu gestartet.

**Lösung:** zurück zum empfohlenen Provider, mit frischem Volume:

```bash
sudo PODMAN_COMPOSE_PROVIDER=podman-compose podman compose -p greenbone-community-edition -f compose.yaml down
sudo podman pod rm -f pod_greenbone-community-edition 2>/dev/null
sudo podman volume rm greenbone-community-edition_gvmd_socket_vol
gb up -d                                     # wieder mit docker-compose
gb ps --format 'table {{.Service}}\t{{.Status}}' | grep gvmd
sudo ls -land $(sudo podman volume inspect greenbone-community-edition_gvmd_socket_vol --format '{{.Mountpoint}}')   # 1001 1001
sudo dnf -y remove podman-compose            # damit nicht versehentlich der falsche Provider greift
```

> Lehre: **Logs → Benutzer im Image → Rechte am Volume → Restart-Policy.** Diese Reihenfolge funktioniert bei fast allen „Container startet nicht“-Fehlern.

*(Falls die Zeit knapp ist: Hands-on 3 nur am Whiteboard besprechen und die Diagnosebefehle am laufenden, gesunden Stack zeigen.)*

## Hands-on 4 – Überblick behalten

```bash
bash ~/material/scripts/container-uebersicht.sh greenbone
sudo podman ps --format 'table {{.Names}}\t{{.Status}}' --filter label=com.docker.compose.project=greenbone-community-edition
sudo podman ps -a --filter status=exited --format '{{.Names}} {{.Status}}'
sudo podman stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}' | sort -k3 -h | tail -8
sudo podman volume ls --filter name=greenbone
sudo podman system df
```

**Cockpit** (`https://192.168.56.20:9090` → *Podman containers*): Filter auf „System“-Container stellen. Dort erscheinen die rootful Greenbone-Container, Logs und eine Konsole für jeden Container.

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

Dazu kommen **zwei Wege nach draußen**, beide über NAT (Tag 4): der Browser **herein** zu nginx (DNAT auf `127.0.0.1:443`, erreichbar per SSH-Tunnel) und der Scanner **hinaus** zum Ziel (MASQUERADE).

### Das Gesamtbild

```
  Laptop: Browser https://127.0.0.1:8443
        │  SSH-Tunnel (Tag 4)
════════╪═══════════════════════  VM2 lab-podman  ══════════════════════════════════════════
        ▼  127.0.0.1:443 ──DNAT──►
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
       │ Pakete an 192.168.56.10 ──MASQUERADE──►
═══════╪════════════════════════════════════════════════════════════════════════════════════
       ▼
  VM1 lab-docker: sieht als Absender 192.168.56.20
```

### Ein Scan von Anfang bis Ende

1. Du klickst in der Oberfläche auf **Start**. Der Browser schickt eine HTTPS-Anfrage durch den SSH-Tunnel an `127.0.0.1:443` auf VM2. netavark leitet sie per **DNAT** an den nginx-Container weiter.
2. **nginx** liefert die Oberfläche selbst als Dateien aus (aus `gsa_data_vol`). Alles unter `/gmp`, `/login` und `/logout` reicht nginx per HTTP an **`gsad:9392`** weiter. Den Namen `gsad` löst der DNS-Dienst des Compose-Netzes auf.
3. **gsad** übersetzt die Anfrage in einen GMP-Befehl, hier `<start_task task_id="…"/>`, und schreibt ihn in den Socket **`/run/gvmd/gvmd.sock`**.
4. **gvmd** ist das Gehirn. Er liest Aufgabe, Ziel und Portliste aus **PostgreSQL** (über den Socket in `/var/run/postgresql`) und schickt per **OSP** den Befehl `<start_scan>` an **`/run/ospd/ospd-openvas.sock`**.
5. **ospd-openvas** startet im **selben Container** den Prozess **`openvas`**, den eigentlichen Scanner. openvas liest die Prüfroutinen (NVTs) als Dateien aus `vt_data_vol` und führt seine Arbeitsdaten („Wissensbasis“) in **redis** über `/run/redis/redis.sock`.
6. openvas schickt Pakete an das Ziel. Sie verlassen den Container über die Bridge `podman1`, netavark ersetzt per **MASQUERADE** die Container-IP durch die IP von VM2. Darum braucht ospd-openvas die Rechte `NET_RAW` und `NET_ADMIN` (siehe `compose.yaml`).
7. Für Prüfungen anhand installierter Paketversionen (Notus, nur bei Scans mit Anmeldedaten) fragt openvas per HTTP **`openvasd:80`**.
8. Die Ergebnisse landen in redis. ospd-openvas sammelt sie ein, gvmd fragt regelmäßig per OSP nach (`<get_scans>`) und speichert sie in PostgreSQL.
9. Öffnest du den Bericht, läuft der Weg rückwärts: Browser → nginx → gsad → gvmd → PostgreSQL.

### Warum so viele Sockets und so wenige Ports?

- **Kein Port, keine Angriffsfläche:** Ein Unix-Socket ist nur im Dateisystem sichtbar. Von außen und aus dem Compose-Netz kommt niemand heran, der das Volume nicht eingehängt hat.
- **Dateirechte sind die Zugangskontrolle:** Wer den Socket öffnen darf, regeln Besitzer und Rechte der Datei. Das ist dieselbe Logik wie bei `chmod` an Tag 1.
- **Schnell:** Kein TCP, keine Prüfsummen, keine Umwege über die Bridge.
- **Nachteil:** Alle beteiligten Container müssen **auf demselben Host** laufen und das **Volume mit passenden Rechten** teilen. Genau das ging in Hands-on 3 schief: `gvmd_socket_vol` gehörte `root`, gvmd läuft als Benutzer `gvmd` (UID 1001) und konnte dort weder PID-Datei noch Socket anlegen.

**Merke:** In den Containern stehen unterschiedliche Benutzernamen vor derselben Datei (in gvmd `gvmd`, in ospd-openvas `ospd-openvas`). Für den Kernel zählt nur die **Nummer** (UID 1001). Namen kommen aus der `/etc/passwd` des jeweiligen Images.

---

## Hands-on 4b – Die Verbindungen nachweisen

Alles hier ist nur Lesen, am Stack ändert sich nichts. `gb` ist der Alias aus Hands-on 1.

**1. Die Briefkästen: vier Socket-Volumes**

```bash
sudo podman volume ls --filter name=socket
gb exec -T gvmd ls -l /run/gvmd /run/ospd            # srw-rw-rw- … gvmd.sock, ospd-openvas.sock
gb exec -T gvmd ls -la /var/run/postgresql | grep PGSQL   # .s.PGSQL.5432 = Socket von PostgreSQL
gb exec -T ospd-openvas ls -l /run/redis              # redis.sock
```

Dieselbe Datei in zwei Containern: Die Inode-Nummer (erste Spalte) ist gleich, die Benutzernamen sind verschieden, die UID ist gleich.

```bash
gb exec -T gvmd         ls -li /run/ospd/ospd-openvas.sock
gb exec -T ospd-openvas ls -li /run/ospd/ospd-openvas.sock
gb exec -T ospd-openvas ls -ln /run/ospd/ospd-openvas.sock   # -n: Nummern statt Namen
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
gb exec -T nginx getent hosts gsad                    # 10.89.0.x  gsad
gb exec -T nginx grep nameserver /etc/resolv.conf     # Gateway des Netzes = aardvark-dns
gb exec -T ospd-openvas cat /etc/openvas/openvas.conf # openvasd_server = http://openvasd:80
gb exec -T ospd-openvas bash -c 'timeout 3 bash -c "</dev/tcp/openvasd/80" && echo "openvasd:80 erreichbar"'
```

**4. Nur eine Haustür**

```bash
sudo podman ps --format '{{.Names}}\t{{.Ports}}' | grep -- '->'
#   …-nginx-1   127.0.0.1:443->443/tcp, 127.0.0.1:9392->9392/tcp     ← nur nginx ist veröffentlicht
```

**Aufgabe 4b.1:** Zeichne das Gesamtbild aus dem Gedächtnis auf ein Blatt: alle Container mit Pfeilen, an jedem Pfeil Briefkasten ✉, Telefon ☎ oder Brett (Dateien). Vergleiche danach mit der Vorlage.

**Aufgabe 4b.2 (Gedankenexperiment, nicht ausführen):** Was fällt aus, wenn jeweils **einer** dieser Container steht: `nginx`, `gsad`, `gvmd`, `pg-gvm`, `ospd-openvas`, `redis-server`? Laufen bereits gestartete Scans weiter?

**Aufgabe 4b.3:** Warum kann man gvmd und ospd-openvas in dieser Compose-Datei **nicht** auf zwei verschiedene VMs verteilen, ohne etwas umzubauen?

## Hands-on 5 – Netzwerk und NAT unter Podman

```bash
sudo podman network ls
sudo podman network inspect greenbone-community-edition_default | jq '.[0] | {name, driver, subnets, dns_enabled}'
ip -br addr | grep -E 'podman|veth'           # Bridge podman1 (Netz 10.89.0.0/24) + veth-Enden
sysctl net.ipv4.ip_forward
sudo podman info --format '{{.Host.NetworkBackend}}'   # netavark
sudo nft list tables                          # RHEL 9: "ip nat" / "ip filter" (netavark schreibt über iptables-nft)
sudo iptables -t nat -S | grep -i netavark | head    # Ketten NETAVARK-HOSTPORT-DNAT, NETAVARK-… 
sudo nft list ruleset | grep -E 'dnat|masquerade' | head
#   ip daddr 127.0.0.1 tcp dport 443  … dnat to 10.89.0.x:443     ← nginx-Container
#   … masquerade                                                   ← ausgehend
```

Vergleich mit Tag 4 (Docker):

| | Docker (VM1) | Podman rootful (VM2) |
|---|---|---|
| Regeln geschrieben von | `dockerd` | `netavark` (bei jedem Container-Start; auf RHEL 9 über iptables-nft, neuere Versionen mit eigener nftables-Tabelle `netavark`) |
| Bridge | `docker0` / `br-<id>` | `podman0` (Standardnetz 10.88.0.0/16), `podman1` … für eigene Netze (Greenbone: 10.89.0.0/24) |
| DNS im Netz | eingebaut (`127.0.0.11`) | `aardvark-dns` (Gateway-IP des Netzes) |
| MASQUERADE ausgehend | ja | ja |
| DNAT für `-p` | ja | ja |
| `127.0.0.1:443` gebunden | ja | ja |

**Aufgabe 5.1 – firewalld und Podman:** Gibt es die Docker-Falle aus Tag 4 auch hier? Starte testweise einen rootful Container mit offenem Port und teste von VM1 aus:

```bash
sudo podman run -d --name fwtest -p 8099:80 docker.io/library/nginx:1.27-alpine
sudo firewall-cmd --list-ports            # 8099 nicht freigegeben
# auf VM1:  curl -s -m3 http://192.168.56.20:8099 | head -2   → erreichbar oder nicht?
sudo podman rm -f fwtest
```

Ergebnis notieren und begründen (Regeln mit `nft list ruleset` nachsehen). Kernaussage: **Nie annehmen, sondern testen**, ob ein veröffentlichter Port von außen erreichbar ist.

### Erreicht der Scanner das Ziel?

```bash
SCANNER=$(sudo podman ps --filter name=ospd-openvas --format '{{.Names}}')
sudo podman exec -it $SCANNER bash
  timeout 3 bash -c '</dev/tcp/192.168.56.10/8080' && echo "Web offen"
  timeout 3 bash -c '</dev/tcp/192.168.56.10/6379' && echo "Redis offen"
  timeout 3 bash -c '</dev/tcp/192.168.56.10/22'   && echo "SSH offen"
  exit
```

Mitschnitt auf **VM1** während des Tests: Welche Absender-IP sieht das Ziel?

```bash
# VM1:
sudo tcpdump -ni any 'tcp port 8080 and tcp[tcpflags] & tcp-syn != 0'
#   192.168.56.20.xxxxx > 192.168.56.10.8080   ← die IP von VM2 (MASQUERADE), nicht die Container-IP
```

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

**Feed-Status prüfen:** *Administration → Feed Status*. Alle vier Feeds (NVT, SCAP, CERT, GVMD_DATA) müssen den Status **Current** haben. Kontrolle auf der Kommandozeile:

```bash
gb logs ospd-openvas | grep -E 'Finished loading VTs'
gb logs gvmd | grep -iE 'update_nvt_cache|Updating|finished' | tail -10
```

Erst wenn alles „Current“ ist, sind unter *Configuration → Scan Configs* „Full and fast“ & Co. mit Tausenden NVTs gefüllt und unter *Port Lists* die Standardlisten vorhanden.

**Option (nur Labor!):** Oberfläche direkt im Labornetz statt per Tunnel. In `/opt/greenbone/compose.override.yaml`:

```yaml
services:
  nginx:
    ports: !override
      - 192.168.56.20:443:443
```

`gb` muss dann zusätzlich `-f /opt/greenbone/compose.override.yaml` bekommen. Danach `gb up -d nginx`. Diskutieren: Warum ist der Tunnel die bessere Lösung?

## Hands-on 7 – Autostart, Neustarttest, Sicherung

Podman hat keinen Daemon, der nach einem Reboot Container wieder startet. Zwei Wege, beide im Test auf EL9 geprüft:

**a) `podman-restart.service` (einfach, aber unvollständig)**: startet beim Booten alle Container mit Restart-Policy `always`. Die Compose-Datei setzt sie über `deploy.restart_policy: condition: any` – aber nur für die Kerndienste.

```bash
sudo podman inspect greenbone-community-edition-gvmd-1 --format '{{.HostConfig.RestartPolicy.Name}}'   # always
sudo systemctl enable podman-restart.service
sudo reboot
# nach dem Neustart:
sudo podman ps -a --format '{{.Names}} {{.Status}}' | sed 's/greenbone-community-edition-//' | sort
```

Ergebnis: gvmd, ospd-openvas, pg-gvm, redis, gsad, nginx laufen, Oberfläche und Scanner funktionieren. Die **Daten-Container** und `openvas` stehen aber auf `Exited (137)` bzw. `(143)` – sie haben keine Restart-Policy und wurden beim Herunterfahren beendet. Das stört den Betrieb nicht (die Daten liegen in den Volumes), sieht in jeder Übersicht aber wie ein Fehler aus. **Gute Übung:** Exit 137/143 erklären (SIGKILL/SIGTERM beim Shutdown).

**b) Empfohlen: eigener systemd-Dienst**, der beim Booten `podman compose up -d` ausführt und damit den kompletten Soll-Zustand herstellt (Vorlage `material/greenbone/greenbone-compose.service`):

```bash
sudo cp ~/material/greenbone/greenbone-compose.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable greenbone-compose.service
sudo reboot
# nach dem Neustart (ca. 2 Minuten warten):
systemctl status greenbone-compose.service --no-pager
sudo journalctl -u greenbone-compose -b --no-pager | tail -5
sudo podman ps -a --format '{{.Names}} {{.Status}}' | sed 's/greenbone-community-edition-//' | sort   # alles Up, Daten-Container (healthy)
```

**Sicherung** der wichtigsten Daten (Datenbank mit Zielen, Aufgaben, Berichten):

```bash
gb exec -T -u postgres pg-gvm pg_dump -Fc gvmd > ~/gvmd-$(date +%F).dump
ls -lh ~/gvmd-*.dump
```

Alternativ ganze Volumes: `sudo podman volume export greenbone-community-edition_psql_data_vol > psql.tar` (nur bei gestopptem Stack konsistent).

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

## Kontrollfragen Tag 6

1. Was passiert technisch, wenn du `sudo podman compose up -d` aufrufst? Welche Rolle spielt `podman.socket`?
2. Warum verwenden wir `docker-compose` als Provider, obwohl keine Docker-Engine installiert ist?
3. `gvmd` startet nicht. Nenne die Diagnose-Schritte in sinnvoller Reihenfolge.
4. Woran erkennst du, dass der Feed vollständig geladen ist? (zwei Wege)
5. Welche Absender-IP sieht das Ziel bei einem Scan von VM2 aus, und warum?
6. Wie sorgst du dafür, dass der Stack nach einem Reboot wieder läuft?
7. Warum macht man den Snapshot heute erst **nach** dem Laden des Feeds?
8. Nenne die drei Wege, auf denen die Greenbone-Container miteinander reden, mit je einem Beispiel. Warum hat nur nginx einen veröffentlichten Port?

## Tagesabschluss

- Eselsbrücken zu Tag 6 wiederholen (Kapitel [Eselsbrücken](eselsbruecken.md))
- Feed-Status „Current“ für alle Feeds sicherstellen (notfalls bis zum Morgen laufen lassen)
- Tageslog, **Snapshot `t6-greenbone-podman`**
