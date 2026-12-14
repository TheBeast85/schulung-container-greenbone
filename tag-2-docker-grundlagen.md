# Tag 2 – Docker-Grundlagen

**Schritt 1 (Teil 2/3)** · System: VM1 `lab-docker`

## Lernziele

- Container vs. virtuelle Maschine erklären; Image, Container, Registry, Layer, Volume
- Docker CE auf RHEL 9 installieren
- Container-Lebenszyklus beherrschen: `run`, `ps`, `logs`, `stop`, `start`, `rm`
- **Eine Shell in einem Container öffnen** – und wissen, was tun, wenn es kein `bash` gibt
- Eigene Images mit Dockerfile bauen, Daten mit Volumes persistieren
- Mehrere Container mit Docker Compose betreiben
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
| 15:30 | Hands-on 7: **Überblick behalten**, Aufräumen |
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
     docker-latest-logrotate docker-logrotate docker-engine podman runc

sudo dnf -y install dnf-plugins-core
sudo dnf config-manager --add-repo https://download.docker.com/linux/rhel/docker-ce.repo
sudo dnf -y install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
sudo docker version
sudo docker run --rm hello-world
```

Ohne `sudo` arbeiten:

```bash
sudo usermod -aG docker schulung
exit            # neu anmelden, damit die Gruppe wirkt
docker ps
```

> ⚠️ **Sicherheit:** Mitglieder der Gruppe `docker` sind faktisch root (`docker run -v /:/host …` kann alles lesen und schreiben). In der Schulung akzeptabel, in Produktion bewusst entscheiden.

Bash-Vervollständigung für Docker ist mit `bash-completion` (Tag 1) aktiv – `docker <Tab><Tab>` ausprobieren.

Begleitmaterial auf die VM holen (vom Arbeitsplatz aus, im Ordner der Schulungsunterlagen):

```powershell
scp -r material schulung@192.168.56.10:~/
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
docker ps
curl http://localhost:8080
docker logs web1                       # Ausgabe des Containers
docker logs -f --tail 20 web1          # live, letzte 20 Zeilen (Strg+C)
docker stop web1 ; docker ps -a
docker start web1
docker restart web1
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
docker run -d --name web1 -p 8080:80 nginx:1.27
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
docker exec -it web1 bash
#           ││
#           │└ -t: Terminal zuweisen (Prompt, Farben, Strg+C)
#           └─ -i: interaktiv, Eingabe offen halten
# Jetzt sind wir IM Container:
hostname                     # Container-ID als Hostname
cat /etc/os-release          # Debian – obwohl der Host RHEL ist!
ls /usr/share/nginx/html
echo "<h1>Geaendert im Container</h1>" > /usr/share/nginx/html/index.html
exit                         # Container läuft weiter (exec beendet nur die Shell)
curl localhost:8080
```

### 3b – Wenn es kein bash gibt

Viele schlanke Images (Alpine, Distroless, Greenbone-Images teils) haben **kein bash**:

```bash
docker run -d --name klein nginx:1.27-alpine
docker exec -it klein bash   # → "executable file not found"
docker exec -it klein sh     # funktioniert (BusyBox-Shell)
```

Reihenfolge zum Ausprobieren: `bash` → `sh` → `/bin/sh` → `ash`. Hat ein Image gar keine Shell (distroless), hilft nur `docker cp`, `docker logs`, `docker inspect` oder ein Debug-Container im selben Namespace:

```bash
docker run -it --rm --network container:web1 --pid container:web1 nicolaka/netshoot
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
docker run -it --rm rockylinux/rockylinux:9 bash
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
docker inspect -f '{{.State.Status}} {{.RestartCount}}' web1
docker diff web1                                       # was wurde im Container verändert?
```

**Aufgabe 3.1:** Lösche `web1` und starte ihn neu mit demselben Befehl. Ist deine geänderte `index.html` noch da? Warum nicht? (→ Hands-on 5)

## Hands-on 4 – Images, Layer, Dockerfile

> **Wozu?** Container entstehen aus Images. Wer Layer und Dockerfile versteht, kann eigene Images bauen (Scan-Ziel an Tag 4) und Images bewerten.
> **Was passiert?** Images ziehen und untersuchen (`history`, `inspect`), dann ein eigenes Image mit Dockerfile bauen und starten.
> **Erfolg erkennst du an:** Dein eigenes Image erscheint in `docker images` und liefert deine Seite aus.

```bash
docker images
docker pull nginx:1.27
docker history nginx:1.27            # die Schichten
docker image inspect nginx:1.27 -f '{{.Config.ExposedPorts}} {{.Config.Cmd}}'
```

Image-Namen vollständig lesen: `docker.io/library/nginx:1.27` = Registry / Namensraum / Repository : Tag. **Podman (Tag 5) verlangt oft den vollständigen Namen.**

### Eigenes Image

```bash
mkdir -p ~/uebung/tag2/meinweb && cd ~/uebung/tag2/meinweb
cat > index.html <<'EOF'
<h1>Mein erstes eigenes Image</h1>
EOF
cat > Dockerfile <<'EOF'
FROM docker.io/library/nginx:1.27-alpine
LABEL maintainer="schulung" kurs="container-tag2"
COPY index.html /usr/share/nginx/html/index.html
RUN apk add --no-cache curl
HEALTHCHECK --interval=30s CMD curl -fs http://localhost/ || exit 1
EXPOSE 80
EOF
docker build -t meinweb:1.0 .
docker images meinweb
docker run -d --name meinweb -p 8082:80 meinweb:1.0
curl localhost:8082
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
docker volume create webdaten
docker run -d --name web-vol -p 8084:80 -v webdaten:/usr/share/nginx/html nginx:1.27
docker exec web-vol sh -c 'echo "<h1>Ich ueberlebe</h1>" > /usr/share/nginx/html/index.html'
docker rm -f web-vol
docker run -d --name web-vol -p 8084:80 -v webdaten:/usr/share/nginx/html nginx:1.27
curl localhost:8084                       # Inhalt ist noch da
docker volume ls ; docker volume inspect webdaten   # Mountpoint unter /var/lib/docker/volumes

# Bind-Mount – ein Host-Verzeichnis
mkdir -p ~/uebung/tag2/html && echo "<h1>Vom Host</h1>" > ~/uebung/tag2/html/index.html
docker run -d --name web-bind -p 8085:80 -v ~/uebung/tag2/html:/usr/share/nginx/html nginx:1.27
curl localhost:8085                       # funktioniert – obwohl SELinux "Enforcing" ist?!
docker info | grep -A3 'Security Options' # nur "seccomp": Docker CE nutzt SELinux standardmäßig NICHT
docker rm -f web-bind
```

**Docker CE auf RHEL lässt SELinux für Container standardmäßig aus.** Container sind dann nur durch Namespaces und seccomp geschützt. Wir schalten es ein, so wie es bei Podman (Tag 5) immer der Fall ist:

```bash
echo '{ "selinux-enabled": true }' | sudo tee /etc/docker/daemon.json
sudo systemctl restart docker             # Achtung: stoppt laufende Container ohne Restart-Policy
docker info | grep -A4 'Security Options' # jetzt auch "selinux"

docker run -d --name web-bind -p 8085:80 -v ~/uebung/tag2/html:/usr/share/nginx/html nginx:1.27
curl -s -o /dev/null -w '%{http_code}\n' localhost:8085      # 403 Forbidden! Warum?
docker logs web-bind 2>&1 | grep -i denied                   # … index.html is forbidden (13: Permission denied)
ls -Z ~/uebung/tag2/html                                     # user_home_t – das darf ein Container (container_t) nicht lesen
docker rm -f web-bind
docker run -d --name web-bind -p 8085:80 -v ~/uebung/tag2/html:/usr/share/nginx/html:Z nginx:1.27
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
mkdir -p ~/uebung/tag2/compose-demo && cd ~/uebung/tag2/compose-demo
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
mkdir html && echo "<h1>Compose-Demo</h1>" > html/index.html
docker compose up -d
docker compose ps
docker compose logs -f web           # Strg+C
docker compose exec werkzeug sh
  apk add --no-cache redis           # im Container
  redis-cli -h cache ping            # PONG – Namensauflösung über Dienstnamen!
  wget -qO- http://web               # Port 80 intern, nicht 8090!
  exit
docker compose stop ; docker compose start
docker compose down                  # Container + Netz weg, Volume bleibt
docker compose down -v               # auch Volumes löschen
```

> **Wichtige Beobachtung:** Innerhalb des Compose-Netzes sprechen Container sich mit **Dienstnamen** und **Container-Ports** an (`cache:6379`, `web:80`). Die Host-Ports (`8090`) sind nur für den Zugriff **von außen**. Das wird an Tag 4 ausführlich behandelt.

## Hands-on 7 – Den Überblick behalten

> **Wozu?** Ab Tag 4 laufen Dutzende Container gleichzeitig. Ohne Filter und Formate verliert man den Überblick.
> **Was passiert?** Ausgaben formatieren und filtern (`--format`, `--filter`, Labels), Compose-Projekte auflisten, CPU, RAM und Plattenplatz ansehen.
> **Erfolg erkennst du an:** Du kannst mit einem Befehl alle beendeten Container oder alle Container eines Projekts zeigen.

Bei 20+ Containern (Greenbone!) braucht man Ordnung:

**1. Sprechende Namen und Projekte.** Compose benennt Container `<projekt>-<dienst>-<nr>` (z. B. `demo-web-1`). Projektname mit `name:` in der Datei oder `-p`.

**2. Formatierte und gefilterte Ausgaben**

```bash
docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'
docker ps -a --filter status=exited
docker ps --filter label=kurs.tag=2
docker ps --filter name=demo
docker ps -q                                 # nur IDs – für Skripte
docker compose ls                            # alle Compose-Projekte
docker compose -p demo ps
docker ps --format '{{.Label "com.docker.compose.project"}}' | sort | uniq -c   # Container je Projekt
```

Dauerhaftes Standardformat in `~/.docker/config.json`:

```json
{ "psFormat": "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}" }
```

**3. Ressourcen und Speicher**

```bash
docker stats                       # CPU/RAM live (Strg+C)
docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}'
docker system df                   # Platz für Images, Container, Volumes, Cache
docker system df -v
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
bash ~/material/scripts/container-uebersicht.sh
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

## Tagesabschluss

- Eselsbrücken zu Tag 2 wiederholen (Kapitel [Eselsbrücken](eselsbruecken.md))

```bash
docker compose -p demo down
docker rm -f $(docker ps -aq)      # alle Übungscontainer löschen (Achtung: wirklich alle!)
```

Tageslog ergänzen, Snapshot `t2-docker`.
