# Tag 2 – Docker-Grundlagen

**Schritt 1 (Teil 2/3)** · System: VM1 `lab-docker`

## Lernziele

- Container vs. virtuelle Maschine erklären; Image, Container, Registry, Layer, Volume
- Docker CE auf RHEL 9 installieren
- Container-Lebenszyklus beherrschen: `run`, `ps`, `logs`, `stop`, `start`, `rm`
- **Eine Shell in einem Container öffnen** – und wissen, was tun, wenn es kein `bash` gibt
- Eigene Images mit Dockerfile bauen, Daten mit Volumes persistieren
- Mehrere Container mit Docker Compose betreiben
- **Einen Dienst skalieren**: mehrere Instanzen desselben Containers starten, Last verteilen, Grenzen erkennen (feste Ports, Daten)
- **Den Überblick über viele Container behalten**

## Zeitplan

| Zeit | Block |
|---|---|
| 09:00 | Wiederholung Tag 1 (TN erklärt) |
| 09:15 | Theorie: Was ist ein Container? |
| 10:00 | Hands-on 1: Docker installieren |
| 10:30 | Hands-on 2: Erste Container, Lebenszyklus |
| 11:15 | Hands-on 3: **Shell im Container**, Dateien kopieren, inspect |
| 12:00 | Mittag |
| 13:00 | Hands-on 4: Images, Layer, Dockerfile |
| 13:45 | Hands-on 5: Volumes, Bind-Mounts, SELinux |
| 14:30 | Hands-on 6: Docker Compose |
| 15:05 | Hands-on 6b: **Skalieren** – mehrere Instanzen eines Dienstes |
| 15:35 | Hands-on 7: **Überblick behalten**, Aufräumen |
| 16:10 | Kontrollfragen, Tageslog, Snapshot `t2-docker` |

---

## Theorie – Was ist ein Container? (45 min)

```
 Virtuelle Maschinen                         Container
┌───────┐┌───────┐┌───────┐          ┌───────┐┌───────┐┌───────┐
│ App A ││ App B ││ App C │          │ App A ││ App B ││ App C │
│ Libs  ││ Libs  ││ Libs  │          │ Libs  ││ Libs  ││ Libs  │
│ Gast- ││ Gast- ││ Gast- │          └───────┘└───────┘└───────┘
│ OS    ││ OS    ││ OS    │          ┌──────────────────────────┐
└───────┘└───────┘└───────┘          │ Container-Engine (Docker │
┌──────────────────────────┐         │ / Podman)                │
│ Hypervisor               │         ├──────────────────────────┤
├──────────────────────────┤         │ EIN Linux-Kernel (Host)  │
│ Hardware                 │         ├──────────────────────────┤
└──────────────────────────┘         │ Hardware / VM            │
                                     └──────────────────────────┘
```

- Ein Container ist ein **normaler Linux-Prozess**, der durch Kernel-Funktionen **isoliert** wird:
  - **Namespaces** – eigene Sicht auf: Prozesse (PID), Netzwerk (NET), Dateisystem (MNT), Hostname (UTS), Benutzer (USER), IPC
  - **cgroups** – Begrenzung von CPU, RAM, I/O
  - **Capabilities / seccomp / SELinux** – Einschränkung der Rechte
- Kein eigener Kernel → startet in Millisekunden, braucht wenig RAM, aber: **Linux-Container brauchen einen Linux-Kernel**.

**Begriffe**

| Begriff | Erklärung | Analogie |
|---|---|---|
| **Image** | unveränderliche Vorlage aus Schichten (Layern) | Installations-DVD / Bauplan |
| **Container** | laufende (oder gestoppte) Instanz eines Images + eine dünne beschreibbare Schicht | installiertes, laufendes Programm |
| **Registry** | Server, der Images speichert (Docker Hub `docker.io`, `quay.io`, `registry.community.greenbone.net`) | App-Store |
| **Tag** | Version eines Images (`nginx:1.27`, `:latest`, `:stable`) | Versionsnummer |
| **Volume** | Speicher, der das Löschen eines Containers überlebt | externe Festplatte |
| **Netzwerk** | virtuelles Netz, in dem Container miteinander sprechen | virtueller Switch |

**Wichtigster Satz des Tages:** *Container sind Wegwerfware.* Alles, was bleiben soll, gehört in ein **Volume** oder ins **Image**.

Docker-Architektur: `docker` (CLI) → spricht über `/run/docker.sock` mit `dockerd` (Daemon, läuft als root) → `containerd` → `runc` (startet den Prozess).

---

## Hands-on 1 – Docker CE installieren

> **Wozu?** Docker ist die Laufzeitumgebung für alle Container bis einschließlich Tag 4.
> **Was passiert?** Konfliktpakete entfernen, die offizielle Docker-Paketquelle einbinden, Engine und Compose-Plugin installieren, den Dienst starten und `schulung` in die Gruppe `docker` aufnehmen.
> **Erfolg erkennst du an:** `docker run --rm hello-world` läuft – auch ohne sudo nach erneuter Anmeldung.

```bash
# Konfliktpakete entfernen (Podman kommt an Tag 5 auf eine eigene VM)
sudo dnf remove -y docker docker-client docker-client-latest docker-common docker-latest \
     docker-latest-logrotate docker-logrotate docker-engine podman runc  # alte bzw. konkurrierende Pakete entfernen (\ am Zeilenende = Befehl geht weiter)

sudo dnf -y install dnf-plugins-core            # bringt "dnf config-manager" mit
sudo dnf config-manager --add-repo https://download.docker.com/linux/rhel/docker-ce.repo  # offizielle Paketquelle von Docker eintragen
sudo dnf -y install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin  # Engine, CLI, containerd sowie die Plugins für build und compose installieren
sudo systemctl enable --now docker              # Dienst dockerd jetzt starten und beim Booten automatisch starten
sudo docker version                             # Version von Client UND Server (Daemon) – antwortet der Daemon?
sudo docker run --rm hello-world                # Testcontainer: Image holen, starten, Text ausgeben, danach löschen (--rm)
```

Ohne `sudo` arbeiten:

```bash
sudo usermod -aG docker schulung  # schulung in die Gruppe docker aufnehmen (wirkt erst nach neuer Anmeldung)
exit            # neu anmelden, damit die Gruppe wirkt
docker ps       # klappt jetzt ohne sudo
```

> ⚠️ **Sicherheit:** Mitglieder der Gruppe `docker` sind faktisch root (`docker run -v /:/host …` kann alles lesen und schreiben). In der Schulung akzeptabel, in Produktion bewusst entscheiden.

Bash-Vervollständigung für Docker ist mit `bash-completion` (Tag 1) aktiv – `docker <Tab><Tab>` ausprobieren.

Begleitmaterial auf die VM holen (vom Arbeitsplatz aus, im Ordner der Schulungsunterlagen):

```powershell
scp -r material schulung@192.168.56.10:~/       # -r: ganzen Ordner material ins Home von schulung auf VM1 kopieren
```

Ab jetzt liegt alles unter `~/material` (siehe `material/README.md`).

## Hands-on 2 – Erste Container, Lebenszyklus

> **Wozu?** Ein Container durchläuft Zustände (erstellt, läuft, beendet, gelöscht). Wer sie kennt, versteht später „Exited (0)“ bei den Greenbone-Einmal-Jobs.
> **Was passiert?** Container starten (vorne und im Hintergrund), Port veröffentlichen, Logs lesen, stoppen, starten, löschen.
> **Erfolg erkennst du an:** `curl http://localhost:8080` liefert die nginx-Seite, und du kannst jeden Zustand mit `docker ps -a` zeigen.

```bash
docker run hello-world                 # Image holen, Container starten, beendet sich
docker ps                              # laufende Container – leer
docker ps -a                           # ALLE Container – hello-world ist "Exited"

docker run -d --name web1 -p 8080:80 nginx:1.27
#          │   │           │          └ Image:Tag
#          │   │           └ Host-Port 8080 → Container-Port 80 (Details Tag 4)
#          │   └ eigener Name statt Zufallsname
#          └ detached = im Hintergrund
docker ps                              # läuft web1? Spalte PORTS zeigt 0.0.0.0:8080->80/tcp
curl http://localhost:8080             # Anfrage an den veröffentlichten Port → nginx-Startseite
docker logs web1                       # Ausgabe des Containers
docker logs -f --tail 20 web1          # live, letzte 20 Zeilen (Strg+C)
docker stop web1 ; docker ps -a        # anhalten (Hauptprozess bekommt SIGTERM); danach mit -a sichtbar als "Exited"
docker start web1                      # denselben Container wieder starten (Inhalt bleibt erhalten)
docker restart web1                    # stop + start in einem Schritt
docker rm web1                         # Fehler: läuft noch
docker rm -f web1                      # stoppen + löschen
```

```
  docker create      docker start        docker stop / Prozess endet
 ─────────────► Created ────────► Running ───────────────────► Exited
      docker run = create + start      ▲  docker start           │
                                       └─────────────────────────┘
                                 docker rm  (nur Created/Exited, sonst rm -f)
```

**Der Container ist ein Prozess auf dem Host:**

```bash
docker run -d --name web1 -p 8080:80 nginx:1.27  # web1 erneut anlegen (falls vorher gelöscht)
ps aux | grep "nginx: master"          # auf dem Host sichtbar!
docker top web1                        # Prozesse aus Sicht von Docker
docker exec web1 ps aux 2>/dev/null || docker exec web1 cat /proc/1/cmdline   # im Container ist nginx PID 1
```

**Aufgabe 2.1:** Starte einen zweiten nginx `web2` auf Host-Port `8081`. Was passiert, wenn du einen dritten Container ebenfalls auf `8081` startest? Lies die Fehlermeldung genau.

## Hands-on 3 – Shell im Container (Kernkompetenz!)

> **Wozu?** Fast jede Fehlersuche führt in den Container hinein: Was sieht der Dienst, welche Dateien hat er, welche Netzwerkverbindungen?
> **Was passiert?** Mit `docker exec` in einen laufenden Container, Varianten ohne bash, als anderer Benutzer, Werkzeug-Container daneben hängen, Dateien kopieren.
> **Erfolg erkennst du an:** Du öffnest in jedem Container eine Shell – auch dort, wo es nur `sh` oder gar keine gibt.

### 3a – In einen laufenden Container gehen: `docker exec`

```bash
docker exec -it web1 bash    # -i offen halten, -t Terminal: interaktive bash IM laufenden Container
#           ││
#           │└ -t: Terminal zuweisen (Prompt, Farben, Strg+C)
#           └─ -i: interaktiv, Eingabe offen halten
# Jetzt sind wir IM Container:
hostname                     # Container-ID als Hostname
cat /etc/os-release          # Debian – obwohl der Host RHEL ist!
ls /usr/share/nginx/html     # Inhalt des Web-Verzeichnisses im Container
echo "<h1>Geaendert im Container</h1>" > /usr/share/nginx/html/index.html  # Startseite im Container überschreiben (nur in DIESEM Container!)
exit                         # Container läuft weiter (exec beendet nur die Shell)
curl localhost:8080          # geänderte Seite kommt zurück
```

### 3b – Wenn es kein bash gibt

Viele schlanke Images (Alpine, Distroless, Greenbone-Images teils) haben **kein bash**:

```bash
docker run -d --name klein nginx:1.27-alpine  # Alpine-Variante: winzig, ohne bash
docker exec -it klein bash   # → "executable file not found"
docker exec -it klein sh     # funktioniert (BusyBox-Shell)
```

Reihenfolge zum Ausprobieren: `bash` → `sh` → `/bin/sh` → `ash`. Hat ein Image gar keine Shell (distroless), hilft nur `docker cp`, `docker logs`, `docker inspect` oder ein Debug-Container im selben Namespace:

```bash
docker run -it --rm --network container:web1 --pid container:web1 nicolaka/netshoot  # Werkzeugkasten im Netz- und Prozess-Namespace von web1 (tcpdump, ss, curl …)
# Werkzeugkasten-Container, sieht Netzwerk und Prozesse von web1
```

### 3c – Als bestimmter Benutzer / als root

```bash
docker exec -it -u root web1 bash        # als root
docker exec -it -u 101 web1 sh           # als UID 101
docker exec web1 nginx -t                # einzelner Befehl ohne Shell
docker exec -e FOO=bar web1 printenv FOO # mit Umgebungsvariable
```

> **Vorschau Tag 4:** Genau so setzt man in Greenbone das Admin-Passwort: `docker compose exec -u gvmd gvmd gvmd --user=admin --new-password=…`

### 3d – Einen neuen Container interaktiv starten: `docker run -it`

```bash
docker run -it --rm rockylinux/rockylinux:9 bash  # -it: interaktiv mit Terminal, --rm: nach exit löschen; bash = Startbefehl
#              └ --rm: nach dem Beenden automatisch löschen
dnf -y install procps-ng ; ps aux        # nur bash und ps – eigene PID-Namespace
exit                                     # Container endet (bash war PID 1)

docker run -it --rm --entrypoint sh nginx:1.27   # Entrypoint überschreiben
```

**Unterschied merken:**

| | `docker run -it IMAGE bash` | `docker exec -it CONTAINER bash` |
|---|---|---|
| erzeugt | **neuen** Container | nichts Neues, betritt **bestehenden** |
| bei `exit` | Container stoppt (wenn bash PID 1 war) | Container läuft weiter |
| typischer Zweck | Image ausprobieren | Fehlersuche im laufenden Dienst |

**Tastenkürzel:** `Strg+P` `Strg+Q` löst sich von einem mit `docker run -it` gestarteten Container, ohne ihn zu beenden; `docker attach` verbindet wieder.

### 3e – Dateien und Metadaten

```bash
docker cp web1:/etc/nginx/nginx.conf ./nginx.conf      # Container → Host
docker cp ./nginx.conf web1:/tmp/                      # Host → Container
docker inspect web1 | less                             # alles (JSON)
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' web1   # IP im Standardnetz
docker inspect -f '{{.State.Status}} {{.RestartCount}}' web1  # -f: nur bestimmte Felder ausgeben (Go-Template)
docker diff web1                                       # was wurde im Container verändert?
```

**Aufgabe 3.1:** Lösche `web1` und starte ihn neu mit demselben Befehl. Ist deine geänderte `index.html` noch da? Warum nicht? (→ Hands-on 5)

## Hands-on 4 – Images, Layer, Dockerfile

> **Wozu?** Container entstehen aus Images. Wer Layer und Dockerfile versteht, kann eigene Images bauen (Scan-Ziel an Tag 4) und Images bewerten.
> **Was passiert?** Images ziehen und untersuchen (`history`, `inspect`), dann ein eigenes Image mit Dockerfile bauen und starten.
> **Erfolg erkennst du an:** Dein eigenes Image erscheint in `docker images` und liefert deine Seite aus.

```bash
docker images                        # lokal vorhandene Images
docker pull nginx:1.27               # Image aus der Registry holen, ohne einen Container zu starten
docker history nginx:1.27            # die Schichten
docker image inspect nginx:1.27 -f '{{.Config.ExposedPorts}} {{.Config.Cmd}}'  # welcher Port ist dokumentiert, welcher Befehl startet beim Containerstart?
```

Image-Namen vollständig lesen: `docker.io/library/nginx:1.27` = Registry / Namensraum / Repository : Tag. **Podman (Tag 5) verlangt oft den vollständigen Namen.**

### Eigenes Image

```bash
mkdir -p ~/uebung/tag2/meinweb && cd ~/uebung/tag2/meinweb  # Build-Verzeichnis anlegen und hineinwechseln
cat > index.html <<'EOF'                        # Datei bis zur Zeile EOF schreiben ('EOF' in Anführungszeichen: nichts ersetzen)
<h1>Mein erstes eigenes Image</h1>
EOF
cat > Dockerfile <<'EOF'                        # Bauplan des Images schreiben (Erklärung in der Tabelle unten)
FROM docker.io/library/nginx:1.27-alpine
LABEL maintainer="schulung" kurs="container-tag2"
COPY index.html /usr/share/nginx/html/index.html
RUN apk add --no-cache curl
HEALTHCHECK --interval=30s CMD curl -fs http://localhost/ || exit 1
EXPOSE 80
EOF
docker build -t meinweb:1.0 .                   # Image bauen: -t Name:Tag, . = Build-Verzeichnis (Dockerfile + Dateien)
docker images meinweb                           # nur Images mit diesem Namen
docker run -d --name meinweb -p 8082:80 meinweb:1.0  # Container aus dem eigenen Image, Host-Port 8082
curl localhost:8082                             # liefert die eigene Seite
docker ps        # Spalte STATUS zeigt (healthy) nach ca. 30 s
```

| Anweisung | Wirkung |
|---|---|
| `FROM` | Basis-Image |
| `RUN` | Befehl beim **Bauen** ausführen → neue Schicht |
| `COPY` | Dateien aus dem Build-Verzeichnis ins Image |
| `ENV` / `ARG` | Umgebungsvariable (Laufzeit) / Build-Variable |
| `EXPOSE` | Doku: dieser Port wird benutzt (veröffentlicht **nicht**!) |
| `CMD` / `ENTRYPOINT` | Befehl beim **Start** des Containers |
| `HEALTHCHECK` | wie Docker prüft, ob der Dienst gesund ist |
| `USER` | Prozess läuft nicht als root |

**Aufgabe 4.1:** Ändere `index.html`, baue `meinweb:1.1`, starte ihn auf Port 8083. Beobachte beim Build, welche Schritte aus dem **Cache** kommen.

## Hands-on 5 – Volumes, Bind-Mounts, SELinux

> **Wozu?** Container sind wegwerfbar, Daten nicht. Greenbone hält Feed und Datenbank in Volumes; geht das Volume verloren, ist der Feed weg.
> **Was passiert?** Named Volume und Bind-Mount ausprobieren, einen Container löschen und neu starten, und erleben, wann SELinux einen Bind-Mount blockiert und wie `:z`/`:Z` das löst.
> **Erfolg erkennst du an:** Daten überleben das Löschen des Containers, und du kannst eine SELinux-Verweigerung erkennen und beheben.

```bash
# Named Volume – Docker verwaltet den Speicherort
docker volume create webdaten             # benanntes Volume anlegen (Docker verwaltet den Speicherort)
docker run -d --name web-vol -p 8084:80 -v webdaten:/usr/share/nginx/html nginx:1.27  # -v Volume:Pfad – das Volume wird im Container unter dem Pfad eingehängt
docker exec web-vol sh -c 'echo "<h1>Ich ueberlebe</h1>" > /usr/share/nginx/html/index.html'  # sh -c '…': mehrere Befehle bzw. Umleitung im Container ausführen
docker rm -f web-vol                      # Container weg – das Volume bleibt
docker run -d --name web-vol -p 8084:80 -v webdaten:/usr/share/nginx/html nginx:1.27  # neuer Container, gleiches Volume
curl localhost:8084                       # Inhalt ist noch da
docker volume ls ; docker volume inspect webdaten   # Mountpoint unter /var/lib/docker/volumes

# Bind-Mount – ein Host-Verzeichnis
mkdir -p ~/uebung/tag2/html && echo "<h1>Vom Host</h1>" > ~/uebung/tag2/html/index.html  # Ordner auf dem Host anlegen und eine Seite hineinschreiben
docker run -d --name web-bind -p 8085:80 -v ~/uebung/tag2/html:/usr/share/nginx/html nginx:1.27  # -v /host/pfad:/container/pfad = Bind-Mount: Host-Ordner direkt im Container
curl localhost:8085                       # funktioniert – obwohl SELinux "Enforcing" ist?!
docker info | grep -A3 'Security Options' # nur "seccomp": Docker CE nutzt SELinux standardmäßig NICHT
docker rm -f web-bind                     # wieder entfernen
```

**Docker CE auf RHEL lässt SELinux für Container standardmäßig aus.** Container sind dann nur durch Namespaces und seccomp geschützt. Wir schalten es ein, so wie es bei Podman (Tag 5) immer der Fall ist:

```bash
echo '{ "selinux-enabled": true }' | sudo tee /etc/docker/daemon.json  # Docker-Einstellung schreiben (tee, weil die Umleitung > sonst ohne root liefe)
sudo systemctl restart docker             # Achtung: stoppt laufende Container ohne Restart-Policy
docker info | grep -A4 'Security Options' # jetzt auch "selinux"

docker run -d --name web-bind -p 8085:80 -v ~/uebung/tag2/html:/usr/share/nginx/html nginx:1.27  # derselbe Bind-Mount, jetzt mit SELinux
curl -s -o /dev/null -w '%{http_code}\n' localhost:8085      # 403 Forbidden! Warum?
docker logs web-bind 2>&1 | grep -i denied                   # … index.html is forbidden (13: Permission denied)
ls -Z ~/uebung/tag2/html                                     # user_home_t – das darf ein Container (container_t) nicht lesen
docker rm -f web-bind                                        # entfernen und mit :Z noch einmal
docker run -d --name web-bind -p 8085:80 -v ~/uebung/tag2/html:/usr/share/nginx/html:Z nginx:1.27  # :Z = SELinux-Label des Ordners für diesen Container umschreiben
curl localhost:8085                       # jetzt geht es
ls -Z ~/uebung/tag2/html                  # Label wurde auf container_file_t:s0:c…,c… geändert
```

> Hinweis zur Fehlersuche: Diese Verweigerung erscheint **nicht** in `sudo ausearch -m avc` (die Richtlinie unterdrückt solche Meldungen). Typisches Bild bei SELinux-Problemen mit Containern: „Permission denied“ im Container-Log, obwohl die normalen Dateirechte (`ls -l`) passen → Label mit `ls -Z` prüfen.

> `:Z` = Label nur für **diesen** Container, `:z` = von **mehreren** Containern teilbar. Niemals `:Z` auf Systemverzeichnisse wie `/home` oder `/etc` anwenden!

## Hands-on 6 – Docker Compose

> **Wozu?** Greenbone besteht aus über 20 Containern. Das geht nur mit einer Beschreibung in einer Datei statt 20 langer `docker run`-Befehle.
> **Was passiert?** Eine `compose.yaml` mit Webserver, Redis und Werkzeug-Container lesen, starten, Logs ansehen und wieder abbauen (mit und ohne Volumes).
> **Erfolg erkennst du an:** `docker compose ps` zeigt alle Dienste `Up`, und `docker compose down` räumt alles in einem Schritt weg.

Viele Container mit vielen Optionen per Hand zu starten ist fehleranfällig. **Compose** beschreibt alles in einer YAML-Datei – Greenbone besteht aus über 20 Diensten und wird genau so betrieben.

YAML-Regeln: **Einrückung mit Leerzeichen (nie Tabs)**, `schluessel: wert`, Listen mit `- `.

```bash
mkdir -p ~/uebung/tag2/compose-demo && cd ~/uebung/tag2/compose-demo  # Arbeitsordner für die Compose-Demo
cp ~/material/compose-demo/compose.yaml .     # oder abtippen, siehe unten
```

`compose.yaml` (liegt auch in `material/compose-demo/`):

```yaml
name: demo
services:
  web:
    image: docker.io/library/nginx:1.27-alpine
    ports:
      - "8090:80"
    volumes:
      - ./html:/usr/share/nginx/html:ro,Z
    depends_on:
      - cache
    labels:
      kurs.tag: "2"
  cache:
    image: docker.io/library/redis:7-alpine
    volumes:
      - redisdaten:/data
    labels:
      kurs.tag: "2"
  werkzeug:
    image: docker.io/library/alpine:3.20
    command: ["sleep", "infinity"]
volumes:
  redisdaten:
```

```bash
mkdir html && echo "<h1>Compose-Demo</h1>" > html/index.html  # Ordner für die Webseite anlegen und eine Startseite hineinschreiben
docker compose up -d                 # alle Dienste aus compose.yaml im Hintergrund (-d) starten
docker compose ps                    # Container DIESES Projekts mit Zustand und Ports
docker compose logs -f web           # Strg+C
docker compose exec werkzeug sh      # Shell im Dienst werkzeug (Dienstname statt Containername!)
  apk add --no-cache redis           # im Container
  redis-cli -h cache ping            # PONG – Namensauflösung über Dienstnamen!
  wget -qO- http://web               # Port 80 intern, nicht 8090!
  exit                               # Shell verlassen, der Container läuft weiter
docker compose stop ; docker compose start  # alle Dienste anhalten bzw. wieder starten (Container bleiben bestehen)
docker compose down                  # Container + Netz weg, Volume bleibt
docker compose down -v               # auch Volumes löschen
```

> **Wichtige Beobachtung:** Innerhalb des Compose-Netzes sprechen Container sich mit **Dienstnamen** und **Container-Ports** an (`cache:6379`, `web:80`). Die Host-Ports (`8090`) sind nur für den Zugriff **von außen**. Das wird an Tag 4 ausführlich behandelt.

## Hands-on 6b – Skalieren: mehrere Instanzen eines Dienstes

> **Wozu?** Ein Container ist schnell gestartet, also kann man von einem Dienst auch **mehrere gleiche Kopien** (Instanzen) laufen lassen: mehr Leistung, und fällt eine Kopie aus, antworten die anderen. An Tag 3 macht Kubernetes das automatisch, an Tag 7 starten wir so einen **zweiten OpenVAS-Scanner**.
> **Was passiert?** Wir starten einen kleinen Webdienst dreimal, schicken Anfragen über einen Verteiler (nginx) und sehen, welche Instanz antwortet. Danach provozieren wir den typischen Fehler „Port schon belegt“ und lernen, warum nicht jeder Dienst einfach vervielfacht werden kann.
> **Erfolg erkennst du an:** `curl` auf Port 8095 liefert abwechselnd verschiedene Hostnamen, und du kannst erklären, warum `--scale web=2` in der Compose-Demo scheitert.

### Begriffe

| Begriff | Bedeutung |
|---|---|
| **Instanz / Replik** | eine von mehreren gleichen Kopien eines Dienstes, gestartet aus demselben Image |
| **horizontal skalieren** | *mehr* Instanzen starten („scale out“) – das zeigen wir hier |
| **vertikal skalieren** | *einer* Instanz mehr CPU/RAM geben (`--cpus`, `--memory`, größere VM) |
| **Lastverteiler (Load Balancer)** | nimmt Anfragen an **einer** Adresse an und verteilt sie auf die Instanzen |
| **zustandslos** | Dienst merkt sich nichts lokal → beliebig vervielfachbar (Webserver mit fester Seite) |
| **zustandsbehaftet** | Dienst hat Daten, Sockets oder Sperren (Datenbank, redis, **Greenbone-Scanner**) → Kopien stören sich gegenseitig, wenn man nichts anpasst |

```
                     ┌──────────► skalieren-app-1  (172.x.0.2)
 curl :8095 ──► lb (nginx) ─────► skalieren-app-2  (172.x.0.5)    alle aus demselben Image,
                     └──────────► skalieren-app-3  (172.x.0.6)    Name "app" liefert 3 IPs
```

### 6b-1 – Drei Instanzen starten

```bash
mkdir -p ~/uebung/tag2/skalieren && cd ~/uebung/tag2/skalieren   # Arbeitsordner anlegen und hineinwechseln
cp ~/material/skalieren/compose.yaml ~/material/skalieren/nginx.conf .   # Compose-Datei und nginx-Konfiguration holen
less compose.yaml                         # lesen: "app" hat KEIN ports:, nur "lb" ist von außen erreichbar
docker compose up -d                      # alle Dienste starten, jeder Dienst einmal
docker compose up -d --scale app=3        # Dienst "app" auf 3 Instanzen bringen (die anderen bleiben, wie sie sind)
docker compose ps --format 'table {{.Name}}\t{{.Service}}\t{{.Status}}'  # nur die Spalten Name, Dienst, Status
#   skalieren-app-1   app   Up …            ← Compose nummeriert: <projekt>-<dienst>-<nr>
#   skalieren-app-2   app   Up …
#   skalieren-app-3   app   Up …
#   skalieren-lb-1    lb    Up …
```

### 6b-2 – Wer antwortet?

```bash
for i in 1 2 3 4 5 6; do curl -s localhost:8095 | grep Hostname; done   # sechsmal abrufen, nur die Zeile mit dem Hostnamen zeigen
#   Schleife: sechsmal dieselbe Adresse abrufen; grep zeigt nur die Zeile mit dem Hostnamen
#   Hostname: fee6837d18bf      ← jede Instanz nennt ihre Container-ID als Hostnamen
#   Hostname: f76f875b26ac      ← verschiedene IDs = verschiedene Instanzen haben geantwortet
docker compose exec werkzeug nslookup app   # Namensauflösung im Compose-Netz fragen
#   Address: 172.23.0.2
#   Address: 172.23.0.6         ← EIN Dienstname, DREI IP-Adressen: das ist der ganze Trick
#   Address: 172.23.0.5
docker compose logs --tail 3 app            # Logs aller Instanzen auf einmal, vorne steht, von welcher
```

Der Container-DNS liefert für den Dienstnamen **alle** IPs, jedes Mal in anderer Reihenfolge. nginx fragt alle 5 Sekunden neu nach (`resolver … valid=5s` in `nginx.conf`) und verteilt die Anfragen auf die gelieferten Adressen. Die Verteilung ist deshalb grob gleichmäßig, aber nicht streng reihum. Wer einen Dienst im selben Netz über seinen Namen anspricht (wie `cache` in der Compose-Demo), bekommt so automatisch eine einfache Lastverteilung.

### 6b-3 – Was passiert beim Ausfall?

```bash
docker rm -f skalieren-app-2                # eine Instanz "abstürzen" lassen (sofort stoppen und löschen)
for i in 1 2 3 4; do curl -s localhost:8095 | grep Hostname; done   # die beiden anderen antworten weiter
docker compose ps                           # nur noch 2 Instanzen – Compose ersetzt sie NICHT von selbst
docker compose up -d --scale app=3          # erst ein neues "up" stellt die gewünschte Anzahl wieder her
```

> **Merke:** Compose prüft den Soll-Zustand nur, wenn du `up` aufrufst. Kubernetes (Tag 3) prüft ihn **ständig** und ersetzt einen fehlenden Pod nach Sekunden von selbst („Self-Healing“).

### 6b-4 – Die Falle: Skalieren ist nicht dauerhaft

```bash
docker compose up -d                        # ohne --scale: Compose nimmt wieder die Anzahl aus der Datei (1)
docker compose ps --format '{{.Name}}'      # app-2 und app-3 sind wieder weg!
```

Dauerhaft gehört die Anzahl **in die Datei**:

```yaml
  app:
    image: docker.io/traefik/whoami:v1.10
    deploy:
      replicas: 3          # bei jedem "docker compose up -d" drei Instanzen
```

### 6b-5 – Grenze 1: feste Host-Ports

```bash
cd ~/uebung/tag2/compose-demo               # die Compose-Demo aus Hands-on 6
docker compose up -d --scale web=2          # web zweimal starten …
#   Error … Bind for 0.0.0.0:8090 failed: port is already allocated
#   ← "8090:80" kann nur EIN Container belegen; die zweite Instanz bleibt "Created" stehen
docker compose ps -a                        # demo-web-2 läuft, demo-web-1 steht auf "Created"
docker compose up -d --scale web=1          # zurück auf eine Instanz
```

Drei Auswege, die du kennen solltest:

| Ausweg | Compose-Zeile | Bewertung |
|---|---|---|
| keinen Host-Port, davor ein Lastverteiler | `app:` ohne `ports:`, `lb:` mit `"8095:80"` | **üblich**, eine Adresse nach außen (unser Beispiel) |
| Port-Bereich | `ports: ["8091-8093:80"]` | jede Instanz bekommt einen eigenen Port; bei Instanz 4 „all ports are allocated“ |
| nur Container-Port | `ports: ["80"]` | Docker wählt einen freien Zufallsport → `docker compose port --index 2 web 80` zeigt ihn |

### 6b-6 – Grenze 2: Daten und Zustand

Gedankenexperiment (nicht ausführen): `docker compose up -d --scale cache=2` in der Compose-Demo.

- Beide redis-Instanzen hätten **ihre eigene** Datenhaltung. Ein `set` landet auf der einen, ein `get` fragt vielleicht die andere → Wert „verschwunden“.
- Hängen beide **dasselbe Volume** ein, schreiben zwei Prozesse in dieselben Dateien → im schlimmsten Fall kaputte Daten.

> **Merke:** **Zustandslose** Dienste (Webseite, Rechenjob) einfach mit `--scale` vervielfachen. **Zustandsbehaftete** Dienste (Datenbank, redis, Greenbone-Scanner) brauchen pro Instanz eigene Daten, eigene Sockets und eine Software, die mit mehreren Kopien umgehen kann. Genau das bauen wir an Tag 7 für einen zweiten OpenVAS-Scanner.

**Aufgabe 6b.1:** Skaliere `app` auf 5 Instanzen und zähle mit `for i in $(seq 1 20); do curl -s localhost:8095 | grep Hostname; done | sort | uniq -c`, wie oft jede Instanz geantwortet hat (im Test: 5/5/2/6/2 – grob verteilt, nicht exakt gleich). Erkläre jeden Teil der Befehlskette.

**Aufgabe 6b.2:** Beobachte mit `docker stats --no-stream`, wie viel RAM eine `app`-Instanz braucht. Wie viele Instanzen könnte die VM theoretisch tragen? Warum ist das bei Greenbone (ein Scanner allein braucht mehrere GB) ganz anders?

Aufräumen:

```bash
cd ~/uebung/tag2/skalieren && docker compose down    # alle Instanzen, lb, werkzeug und das Netz entfernen
```

## Hands-on 7 – Den Überblick behalten

> **Wozu?** Ab Tag 4 laufen Dutzende Container gleichzeitig. Ohne Filter und Formate verliert man den Überblick.
> **Was passiert?** Ausgaben formatieren und filtern (`--format`, `--filter`, Labels), Compose-Projekte auflisten, CPU, RAM und Plattenplatz ansehen.
> **Erfolg erkennst du an:** Du kannst mit einem Befehl alle beendeten Container oder alle Container eines Projekts zeigen.

Bei 20+ Containern (Greenbone!) braucht man Ordnung:

**1. Sprechende Namen und Projekte.** Compose benennt Container `<projekt>-<dienst>-<nr>` (z. B. `demo-web-1`). Projektname mit `name:` in der Datei oder `-p`.

**2. Formatierte und gefilterte Ausgaben**

```bash
docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'  # Tabelle nur mit Name, Status, Ports
docker ps -a --filter status=exited          # nur beendete Container
docker ps --filter label=kurs.tag=2          # nur Container mit diesem Label
docker ps --filter name=demo                 # nur Container, deren Name "demo" enthält
docker ps -q                                 # nur IDs – für Skripte
docker compose ls                            # alle Compose-Projekte
docker compose -p demo ps                                                       # Container eines bestimmten Projekts, egal in welchem Ordner man steht
docker ps --format '{{.Label "com.docker.compose.project"}}' | sort | uniq -c   # Container je Projekt
```

Dauerhaftes Standardformat in `~/.docker/config.json`:

```json
{ "psFormat": "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}" }
```

**3. Ressourcen und Speicher**

```bash
docker stats                       # CPU/RAM live (Strg+C)
docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}'  # einmalige Momentaufnahme statt Live-Ansicht, nur CPU und RAM
docker system df                   # Platz für Images, Container, Volumes, Cache
docker system df -v                # -v: aufgeschlüsselt je Image, Container und Volume
docker events --since 10m          # was ist passiert? (Start, Stop, Die, OOM …)
```

**4. Aufräumen** (vorsichtig – vorher lesen, was gelöscht wird!)

```bash
docker container prune             # alle gestoppten Container
docker image prune                 # unbenutzte "dangling" Images
docker volume prune                # unbenutzte Volumes  ⚠️ Daten!
docker system prune                # alles obige außer Volumes
```

**5. Das Hilfsskript** `material/scripts/container-uebersicht.sh` zeigt Projekte, Container, Ports, Netze und Speicher auf einen Blick (funktioniert mit Docker **und** Podman):

```bash
bash ~/material/scripts/container-uebersicht.sh  # Projekte, Container, Ports, Netze und Speicher auf einen Blick
```

**Aufgabe 7.1 (Abschluss):** Ohne nachzusehen: Starte die Compose-Demo neu, öffne eine Shell im `cache`-Container, setze mit `redis-cli set kurs docker` einen Wert, lösche das Projekt **ohne** Volumes, starte es neu und lies den Wert wieder aus. Zeige danach alle Container mit Label `kurs.tag=2` in einer Tabelle mit Name und Status.

---

## Weiterlesen

Öffentliche Quellen zum Vertiefen (DE = Deutsch, EN = Englisch):

- [Docker: Was ist ein Container?](https://docs.docker.com/get-started/docker-concepts/the-basics/what-is-a-container/) (EN): Einstieg der offiziellen Docker-Lernreihe
- [Docker Engine auf RHEL installieren](https://docs.docker.com/engine/install/rhel/) (EN): die Quelle unserer Installationsschritte
- [`docker run` im Detail](https://docs.docker.com/engine/containers/run/) (EN): alle Optionen für Ports, Volumes, Neustart, Ressourcen
- [Dockerfile-Referenz](https://docs.docker.com/reference/dockerfile/) (EN) und [Best Practices für Dockerfiles](https://docs.docker.com/build/building/best-practices/) (EN): Schichten, Cache, kleine und sichere Images
- [Volumes](https://docs.docker.com/engine/storage/volumes/) (EN) und [Bind-Mounts](https://docs.docker.com/engine/storage/bind-mounts/) (EN), inkl. SELinux-Optionen `:z`/`:Z`
- [Docker Compose](https://docs.docker.com/compose/) (EN): Einstieg und Referenz, Grundlage für Tag 4 und 6
- [Docker-CLI-Referenz](https://docs.docker.com/reference/cli/docker/) (EN): jeder Befehl mit allen Optionen
- [Open Container Initiative](https://opencontainers.org/) (EN): der Standard, dank dem Docker- und Podman-Images austauschbar sind

## Kontrollfragen Tag 2

1. Was ist der Unterschied zwischen Image und Container?
2. Warum ist eine Änderung in einem Container nach `docker rm` weg? Wie verhindert man das?
3. `docker exec -it x bash` meldet „executable file not found“. Was tust du?
4. Was ist der Unterschied zwischen `docker run -it … bash` und `docker exec -it … bash`?
5. Was bewirkt `-p 8080:80`? Welcher Port ist auf dem Host, welcher im Container?
6. Warum braucht ein Bind-Mount auf RHEL oft `:Z`?
7. Wie findest du heraus, welche Container zu welchem Compose-Projekt gehören?
8. Warum ist die Gruppe `docker` sicherheitskritisch?
9. Was bewirkt `docker compose up -d --scale app=3`, und warum sind die zusätzlichen Instanzen nach einem einfachen `docker compose up -d` wieder weg?
10. Warum lässt sich ein Dienst mit `ports: ["8090:80"]` nicht auf zwei Instanzen skalieren? Nenne zwei Auswege.
11. Was ist der Unterschied zwischen einem zustandslosen und einem zustandsbehafteten Dienst, und was folgt daraus fürs Skalieren?

## Tagesabschluss

- Eselsbrücken zu Tag 2 wiederholen (Kapitel [Eselsbrücken](eselsbruecken.md))

```bash
docker compose -p demo down        # Compose-Demo abbauen (Volumes bleiben)
docker compose -p skalieren down 2>/dev/null  # Skalier-Beispiel abbauen; 2>/dev/null verschluckt die Meldung, falls es schon weg ist
docker rm -f $(docker ps -aq)      # alle Übungscontainer löschen (Achtung: wirklich alle!)
```

Tageslog ergänzen, Snapshot `t2-docker`.
