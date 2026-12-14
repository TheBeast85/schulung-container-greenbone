# Tag 6 – Greenbone Community Edition auf Podman

**Schritt 4** · System: VM2 `lab-podman` (rootful Podman) · VM1 läuft als Ziel weiter

## Lernziele

- den Greenbone-Community-Stack mit **rootful Podman** betreiben
- erklären, wie `podman compose` funktioniert (Provider `docker-compose` bzw. `podman-compose`, Podman-API-Socket)
- einen typischen Start-Fehler (Volume-Rechte, Startreihenfolge) an den Logs erkennen und beheben
- den Stack von außen sicher erreichen (SSH-Tunnel), Admin-Passwort setzen, Feed-Status prüfen
- Autostart nach Reboot einrichten, Ressourcen und Container im Blick behalten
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
| 13:00 | Hands-on 5: Netzwerk und NAT unter Podman, Scanner → Ziel |
| 13:45 | Hands-on 6: Zugriff per SSH-Tunnel, Passwort, Feed-Status |
| 14:30 | Hands-on 7: Autostart, Neustarttest, Sicherung |
| 15:30 | Puffer: Feed-Wartezeit, Wiederholung, Vorbereitung Tag 7 |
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

## Kontrollfragen Tag 6

1. Was passiert technisch, wenn du `sudo podman compose up -d` aufrufst? Welche Rolle spielt `podman.socket`?
2. Warum verwenden wir `docker-compose` als Provider, obwohl keine Docker-Engine installiert ist?
3. `gvmd` startet nicht. Nenne die Diagnose-Schritte in sinnvoller Reihenfolge.
4. Woran erkennst du, dass der Feed vollständig geladen ist? (zwei Wege)
5. Welche Absender-IP sieht das Ziel bei einem Scan von VM2 aus, und warum?
6. Wie sorgst du dafür, dass der Stack nach einem Reboot wieder läuft?
7. Warum macht man den Snapshot heute erst **nach** dem Laden des Feeds?

## Tagesabschluss

- Feed-Status „Current“ für alle Feeds sicherstellen (notfalls bis zum Morgen laufen lassen)
- Tageslog, **Snapshot `t6-greenbone-podman`**
