# Tag 5 – Podman: Docker-Wissen übertragen und erweitern

**Schritt 3** · System: VM2 `lab-podman` (neu) · VM1 läuft weiter als Scan-Ziel

## Lernziele

- RHEL 9 selbstständig aufsetzen (Wiederholung Tag 1 im Schnelldurchlauf)
- Podman installieren und erklären, was es von Docker unterscheidet (daemonlos, rootless, Pods, systemd)
- Alle Docker-Befehle der Tage 2 und 4 mit Podman ausführen, inkl. **Shell im Container**
- rootless und rootful bewusst wählen und die Folgen fürs Netzwerk (pasta vs. Bridge/NAT) kennen
- Pods anlegen, Kubernetes-YAML mit `podman kube` erzeugen und abspielen
- Container per **Quadlet/systemd** automatisch starten
- Container mit **Cockpit** im Browser überblicken
- Compose-Dateien mit Podman betreiben (Vorbereitung für Tag 6)

## Zeitplan

| Zeit | Block |
|---|---|
| 09:00 | Wiederholung Tag 4 (NAT an der Tafel erklären lassen) |
| 09:15 | Hands-on 1: VM2 installieren (TN allein, Trainer beobachtet) |
| 10:15 | Theorie: Podman vs. Docker |
| 10:45 | Hands-on 2: Podman installieren, erste Container, Shell, Registries |
| 11:30 | Hands-on 3: rootless vs. rootful – Benutzer, Ports, Netzwerk |
| 12:00 | Mittag |
| 13:00 | Hands-on 4: Pods und `podman kube` |
| 13:45 | Hands-on 5: Volumes und SELinux unter Podman |
| 14:15 | Hands-on 6: Compose mit Podman |
| 15:00 | Hands-on 7: Quadlet/systemd und Cockpit |
| 15:50 | Kontrollfragen, Snapshot `t5-podman` |

---

## Hands-on 1 – VM2 installieren

> **Wozu?** Podman bekommt eine eigene VM, damit sich Docker und Podman nicht in die Quere kommen. VM1 bleibt als Scan-Ziel unverändert.
> **Was passiert?** Installation wie an Tag 1 mit Hostname `lab-podman` und IP `192.168.56.20`, dann prüfen, ob VM2 die VM1 und das Ziel erreicht, und das Material kopieren.
> **Erfolg erkennst du an:** `curl -sI http://192.168.56.10:8080` von VM2 aus zeigt den Apache des Ziels.

Wie Tag 1, Hands-on 1–2, mit diesen Werten:

- Hostname `lab-podman`, Host-Only-IP `192.168.56.20/24`
- Software Selection „Server“, Benutzer `schulung` (Administrator)
- registrieren, `sudo dnf -y update`, Neustart, SSH vom Arbeitsplatz testen
- Prüfen: `ping -c2 192.168.56.10` (VM1) und `curl -sI http://192.168.56.10:8080 | head -3` (Ziel erreichbar)
- Material übertragen: `scp -r material schulung@192.168.56.20:~/`

## Theorie – Podman vs. Docker (30 min)

```
Docker:   docker (CLI) ──Socket──► dockerd (root, Daemon) ──► containerd ──► runc ──► Container
Podman:   podman (CLI) ─────────── fork/exec ─────────────► conmon ──► crun ──► Container
```

| Eigenschaft | Docker | Podman |
|---|---|---|
| Daemon | ja, `dockerd` läuft dauerhaft als root | **nein** – jeder Container ist Kindprozess von `conmon` |
| Rootless | möglich, aber Sonderfall | **Standard**, Container gehören dem Benutzer |
| Kommandozeile | `docker …` | identisch: `podman …` (`alias docker=podman` funktioniert weitgehend) |
| Pods | nein | **ja**, wie in Kubernetes |
| Kubernetes-YAML | nein | `podman kube generate` / `podman kube play` |
| Autostart | Restart-Policy über den Daemon | **systemd** (Quadlet) |
| Compose | `docker compose` | `podman compose` (ruft `podman-compose` oder `docker-compose` auf) |
| Images | OCI | OCI – **dieselben Images** |
| Speicherort | `/var/lib/docker` | root: `/var/lib/containers`, rootless: `~/.local/share/containers` |
| Netzwerk (rootful) | Bridge + iptables/nftables NAT | Bridge (`podman0`) + NAT über **netavark** |
| Netzwerk (rootless) | – | **pasta** (Podman 5): Netzwerkstack im Benutzerraum, kein echtes NAT im Kernel |
| Bei Red Hat | nicht im Lieferumfang, nicht unterstützt | **Standard-Container-Werkzeug**, von Red Hat unterstützt |

Werkzeug-Familie: **Podman** (Container betreiben), **Buildah** (Images bauen), **Skopeo** (Images kopieren/inspizieren ohne Pull).

## Hands-on 2 – Podman installieren, erste Container, Shell

> **Wozu?** Docker-Wissen übertragen: Fast jeder Befehl heißt gleich, nur ohne Daemon und ohne sudo.
> **Was passiert?** Podman mit den Container-Werkzeugen installieren, `podman info` lesen und die Befehle von Tag 2 (run, ps, logs, exec) wiederholen. Dazu Kurznamen und Registries.
> **Erfolg erkennst du an:** nginx läuft als normaler Benutzer, und du öffnest eine Shell im Container wie bei Docker.

```bash
sudo dnf -y install container-tools        # podman, buildah, skopeo, crun, netavark, aardvark-dns …
sudo dnf -y install bash-completion tcpdump bind-utils jq git
podman version
podman info | less                          # rootless? Speicherpfad? Netzwerk-Backend?
podman info --format '{{.Host.NetworkBackend}} {{.Host.OCIRuntime.Name}} rootless={{.Host.Security.Rootless}}'
```

Die bekannten Befehle – diesmal **ohne sudo und ohne Daemon**:

```bash
podman run -d --name web1 -p 8080:80 docker.io/library/nginx:1.27
podman ps
curl localhost:8080
podman logs web1
podman exec -it web1 bash                   # Shell im Container – genau wie bei Docker
  cat /etc/os-release ; exit
podman exec -it -u root web1 bash
podman run -it --rm registry.access.redhat.com/ubi9/ubi bash   # Red Hats Universal Base Image
  dnf -y install procps-ng && ps aux ; exit
podman stop web1 ; podman rm web1
```

### Kurznamen und Registries

```bash
podman pull nginx                           # klappt: für bekannte Namen gibt es Aliase …
grep -h -A1 '# nginx' /etc/containers/registries.conf.d/*   # … "nginx" = "docker.io/library/nginx"
podman pull nicolaka/netshoot               # ohne Alias: Podman fragt interaktiv nach der Registry
                                            # (in Skripten ohne Terminal: "short-name resolution enforced but cannot prompt without a TTY")
cat /etc/containers/registries.conf | grep -v '^#' | grep -v '^$'
ls /etc/containers/registries.conf.d/       # Aliase für bekannte Kurznamen
```

**Regel für diese Schulung: Images immer voll qualifiziert angeben** (`docker.io/library/nginx:1.27`). Das vermeidet Rückfragen in Skripten und schützt vor gleichnamigen Images in anderen Registries (Sicherheitsaspekt „Image-Spoofing“).

### Wo ist der Daemon?

```bash
ps aux | grep -E 'dockerd|podman' | grep -v grep     # kein Daemon
podman run -d --name web2 docker.io/library/nginx:1.27-alpine
ps -ef --forest | grep -B1 -A2 conmon                # conmon ist der Elternprozess
```

## Hands-on 3 – rootless vs. rootful

> **Wozu?** Der wichtigste Unterschied zu Docker: Jeder Benutzer hat eigene Container. Für Greenbone an Tag 6 ist das die Grundlage, die Falle ist `sudo podman`.
> **Was passiert?** Container mit und ohne sudo vergleichen, User-Namespaces sichtbar machen (root im Container = `schulung` auf dem Host) und die Grenzen von rootless erleben (Ports unter 1024, Netzwerk über pasta).
> **Erfolg erkennst du an:** Du kannst zeigen, dass `podman ps` und `sudo podman ps` verschiedene Welten sind und welcher Host-Benutzer hinter root im Container steckt.

```bash
podman ps                    # Container von schulung
sudo podman ps               # Container von root – eine VÖLLIG getrennte Welt!
podman images ; sudo podman images
```

> **Überblick-Falle Nr. 1 bei Podman:** Jeder Benutzer hat seine eigenen Container, Images, Volumes und Netze. „Mein Container ist weg“ heißt oft: mit bzw. ohne `sudo` gestartet. Deshalb zeigt `container-uebersicht.sh` beide Welten an.

### User-Namespaces (rootless)

```bash
podman run --rm docker.io/library/alpine:3.20 id          # uid=0(root) – im Container
podman run -d --name schlaf docker.io/library/alpine:3.20 sleep 600
ps -o user,pid,cmd -C sleep                               # auf dem Host: Benutzer schulung!
grep schulung /etc/subuid /etc/subgid                     # zugewiesener UID-Bereich
podman unshare cat /proc/self/uid_map
podman rm -f schlaf
```

Root im Container ist bei rootless **kein** root auf dem Host → Ausbruch aus dem Container ist deutlich weniger gefährlich.

### Grenzen von rootless

```bash
podman run -d --name web80 -p 80:80 docker.io/library/nginx:1.27-alpine
# Error: … cannot expose privileged port 80 …
sysctl net.ipv4.ip_unprivileged_port_start          # 1024
```

Netzwerk-Vergleich:

```bash
# rootless: pasta – der Container übernimmt die Adressen des Hosts, kein podman0-Bridge im Host
podman run --rm docker.io/library/alpine:3.20 ip addr
podman network ls

# rootful: Bridge podman0 + NAT wie bei Docker
sudo podman run --rm docker.io/library/alpine:3.20 ip addr      # 10.88.0.x
sudo podman network ls ; sudo podman network inspect podman
ip -br addr | grep podman0                                          # existiert nur, solange ein rootful Container läuft
sudo nft list ruleset | grep -i -B2 -A5 netavark | head -40         # NAT-Regeln von netavark
```

| | rootless (pasta) | rootful (netavark-Bridge) |
|---|---|---|
| Container-IP | übernimmt Host-Adresse / eigenes kleines Netz im Namespace | eigene IP im Netz `10.88.0.0/16` bzw. eigenem Netz |
| Ports < 1024 | nein (ohne sysctl-Änderung) | ja |
| Raw-Sockets (Ping, SYN) | gehen über pasta, das sie in normale Pings/Verbindungen übersetzt | gehen unverändert hinaus (mit `NET_RAW`) |
| Quell-IP beim Ziel | Host-IP (pasta) | Host-IP (MASQUERADE) |
| Veröffentlichte Ports und firewalld | firewalld **gilt** | firewalld wird **umgangen** (wie Docker) |
| Sicherheit | **höher** | wie Docker |

**Entscheidung für Tag 6:** Auch den Greenbone-Stack betreiben wir **rootless**, als Benutzer `schulung` und ohne sudo. Gründe: kein root im Betrieb, ein Ausbruch aus dem Scanner-Container landet nicht als root auf dem Host, und firewalld gilt für veröffentlichte Ports. Der Preis: Der Admin muss einmal vorbereiten (Linger für den Autostart, Port 443 per sysctl, genug Platz in `/home`), und die Raw-Pakete des Scanners laufen durch pasta. Was das für Scans bedeutet, messen wir an Tag 6 nach.

## Hands-on 4 – Pods und `podman kube`

> **Wozu?** Die Brücke zu Tag 3: Podman kennt Pods wie Kubernetes und kann Kubernetes-YAML erzeugen und abspielen.
> **Was passiert?** Einen Pod mit zwei Containern anlegen, die sich über localhost erreichen, daraus YAML erzeugen (`podman kube generate`) und die Dateien von Tag 3 mit `podman kube play` starten.
> **Erfolg erkennst du an:** Der Helfer-Container erreicht nginx über `localhost`, und eine YAML-Datei von Tag 3 läuft unter Podman.

Ein **Pod** ist wie an Tag 3: mehrere Container teilen sich einen Netz-Namespace. Podman startet dazu einen kleinen **Infra-Container**, der den Namespace hält.

```bash
podman pod create --name webpod -p 8088:80
podman run -d --pod webpod --name webpod-nginx docker.io/library/nginx:1.27-alpine
podman run -d --pod webpod --name webpod-helfer docker.io/library/alpine:3.20 sleep infinity
podman pod ps
podman ps --pod                                     # Spalte POD NAME (plus "<id>-infra" = Infra-Container)
podman exec -it webpod-helfer sh -c 'wget -qO- http://localhost | head -3'   # über localhost!
curl localhost:8088
```

Von Podman nach Kubernetes – und zurück:

```bash
podman kube generate webpod > webpod.yaml
less webpod.yaml                                   # gültiges Kubernetes-Manifest (vgl. Tag 3)
podman pod rm -f webpod                            # Warnung "StopSignal SIGTERM failed … SIGKILL" ist bei sleep-Containern normal
podman kube play webpod.yaml                       # aus YAML wieder starten
podman pod ps
podman kube down webpod.yaml

podman kube play ~/material/k8s/02-pod-zwei-container.yaml   # Manifest von Tag 3 direkt in Podman
podman ps --pod
podman kube down ~/material/k8s/02-pod-zwei-container.yaml
```

> Damit ist der Kreis zu Tag 3 geschlossen: Dasselbe YAML läuft in Kubernetes und in Podman.

## Hands-on 5 – Volumes und SELinux unter Podman

> **Wozu?** Podman setzt SELinux immer durch. Wer das nicht kennt, sucht bei einem 403 lange an der falschen Stelle.
> **Was passiert?** Einen Bind-Mount ohne und mit `:Z` testen, die SELinux-Meldung im Audit-Log finden, ein Volume anlegen und als Sicherung exportieren.
> **Erfolg erkennst du an:** Erst 403, nach `:Z` die eigene Seite; `ls -Z` zeigt den geänderten Kontext.

```bash
mkdir -p ~/uebung/tag5/html && echo '<h1>Podman + SELinux</h1>' > ~/uebung/tag5/html/index.html
podman run -d --name sel1 -p 8085:80 -v ~/uebung/tag5/html:/usr/share/nginx/html docker.io/library/nginx:1.27-alpine
curl -s localhost:8085 | head -2           # 403 – SELinux (Podman setzt SELinux immer durch)
sudo ausearch -m avc -ts recent | grep -m2 nginx
podman rm -f sel1
podman run -d --name sel1 -p 8085:80 -v ~/uebung/tag5/html:/usr/share/nginx/html:Z docker.io/library/nginx:1.27-alpine
curl -s localhost:8085
ls -Z ~/uebung/tag5/html

podman volume create daten ; podman volume inspect daten     # rootless: ~/.local/share/containers/storage/volumes
podman volume export daten > daten.tar                       # Sicherung eines Volumes (wichtig für Tag 7)
podman rm -f sel1
```

## Hands-on 6 – Compose mit Podman

> **Wozu?** Greenbone kommt als Compose-Datei. Hier sehen wir zum ersten Mal, wie Compose-Dateien unter Podman laufen.
> **Was passiert?** EPEL einbinden, `podman-compose` installieren und die Compose-Demo von Tag 2 unverändert starten. Dabei achten wir darauf, was mit `depends_on`, `restart` und Healthchecks passiert.
> **Erfolg erkennst du an:** `podman compose ps` zeigt die Demo-Dienste, und die Seite antwortet.

```bash
# RHEL 9:
sudo subscription-manager repos --enable codeready-builder-for-rhel-9-$(arch)-rpms
sudo dnf -y install https://dl.fedoraproject.org/pub/epel/epel-release-latest-9.noarch.rpm
# Rocky Linux 9 / AlmaLinux 9 stattdessen:
#   sudo dnf -y install epel-release && sudo crb enable
sudo dnf -y install podman-compose
podman compose version          # "podman compose" ruft den installierten Provider auf
```

Die Compose-Demo von Tag 2 unverändert mit Podman:

```bash
cp -r ~/material/compose-demo ~/uebung/tag5/ && cd ~/uebung/tag5/compose-demo
podman compose up -d
podman compose ps
podman ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}\t{{.Labels}}'
podman compose exec werkzeug sh -c 'apk add -q redis && redis-cli -h cache ping'
podman compose logs web
podman compose down
```

Unterschiede beobachten: Containernamen (`demo_web_1` vs. `demo-web-1` je nach Provider), Netzname, Labels (`io.podman.compose.project`).

**Aufgabe 6.1:** Was passiert mit `depends_on`, `restart:` und Healthchecks? Lies dazu `podman compose up` aufmerksam mit. (Hinweis: Restart-Policies benötigen bei Podman für den Neustart nach einem Reboot zusätzlich `podman-restart.service` – siehe Tag 6.)

## Hands-on 7 – Autostart mit Quadlet/systemd, Überblick mit Cockpit

> **Wozu?** Ohne Daemon startet nach einem Reboot niemand die Container. Diese Aufgabe übernimmt systemd, und genau so läuft Greenbone ab Tag 6 im Dauerbetrieb.
> **Was passiert?** Einen Container als Quadlet-Datei beschreiben, systemd daraus einen Dienst machen lassen, Linger einschalten, neu starten und prüfen. Danach Cockpit als grafischen Überblick.
> **Erfolg erkennst du an:** Nach dem Reboot läuft `kursweb` ohne Anmeldung, und Cockpit zeigt die Benutzer-Container.

### Quadlet

Statt eines Daemons übernimmt **systemd** das Starten und Überwachen. Man beschreibt einen Container in einer `.container`-Datei, systemd erzeugt daraus einen Dienst.

```bash
mkdir -p ~/.config/containers/systemd
cp ~/material/podman/kursweb.container ~/.config/containers/systemd/
cat ~/.config/containers/systemd/kursweb.container
systemctl --user daemon-reload
systemctl --user start kursweb
systemctl --user status kursweb
podman ps                                   # Container "kursweb" läuft
curl localhost:8086
journalctl --user -u kursweb -n 20
loginctl enable-linger schulung             # Benutzerdienste laufen auch ohne Anmeldung / nach Reboot
sudo reboot
# nach dem Neustart:
podman ps                                   # kursweb läuft wieder
```

Inhalt von `material/podman/kursweb.container`:

```ini
[Unit]
Description=Kurs-Webserver per Quadlet

[Container]
ContainerName=kursweb
Image=docker.io/library/nginx:1.27-alpine
PublishPort=8086:80
Label=kurs.tag=5
AutoUpdate=registry

[Service]
Restart=always

[Install]
WantedBy=default.target
```

Bonus: `podman auto-update --dry-run` zeigt, ob es neuere Images gibt (wegen `AutoUpdate=registry`).

### Cockpit – grafischer Überblick

```bash
sudo dnf -y install cockpit cockpit-podman
sudo systemctl enable --now cockpit.socket
sudo firewall-cmd --permanent --add-service=cockpit && sudo firewall-cmd --reload
```

Browser am Arbeitsplatz: **https://192.168.56.20:9090** (Zertifikatswarnung bestätigen), anmelden als `schulung`. Menüpunkt **Podman containers**: Container, Pods, Images, Logs, **Konsole im Container**, CPU/RAM – getrennt nach Benutzer- und System-Containern (rootless/rootful).

## Abschlussübung Tag 5 (ohne Vorlage)

> **Wozu?** Selbst prüfen, ob die Docker-Befehle wirklich auf Podman übertragen sind – ohne Vorlage, wie im Alltag.
> **Was passiert?** Das Ziel-Image von Tag 4 mit Podman bauen, rootless starten, hineinschauen, auflisten und aufräumen.
> **Erfolg erkennst du an:** Alle fünf Schritte gelingen ohne Nachschlagen in den Tag-5-Unterlagen.

1. Baue das Ziel-Image von Tag 4 (`~/material/ziel/web`) mit **Podman** als `localhost/lab-ziel-web:test`.
2. Starte es **rootless** auf Port 8180.
3. Öffne eine Shell darin und zeige die Apache-Version an (`httpd -v`).
4. Zeige alle deine Container mit Name, Image und Ports in einer Tabelle.
5. Räume alles wieder auf.

## Weiterlesen

Öffentliche Quellen zum Vertiefen (DE = Deutsch, EN = Englisch):

- [Red Hat: Building, running, and managing containers](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html-single/building_running_and_managing_containers/index) (EN): das offizielle RHEL-9-Handbuch zu Podman, Buildah, Skopeo, rootless, Quadlet und Cockpit
- [Podman-Dokumentation](https://docs.podman.io/en/latest/) (EN): offizielle Referenz aller Befehle
- [Rocky Linux Docs: Podman](https://docs.rockylinux.org/guides/containers/podman_guide/) (EN): Einstieg auf einem RHEL-kompatiblen System
- [Rootless-Tutorial](https://github.com/podman-container-tools/podman/blob/main/docs/tutorials/rootless_tutorial.md) (EN): Benutzer-Namespaces, `subuid`, Grenzen von rootless
- [Quadlet (`podman-systemd.unit`)](https://docs.podman.io/en/latest/markdown/podman-systemd.unit.5.html) (EN): alle Schlüssel für `.container`-, `.pod`- und `.volume`-Dateien
- [`podman kube play`](https://docs.podman.io/en/latest/markdown/podman-kube-play.1.html) (EN): welche Kubernetes-Felder Podman versteht
- [`registries.conf`](https://github.com/containers/image/blob/main/docs/containers-registries.conf.5.md) (EN): Kurznamen, Aliase, Suchreihenfolge der Registries
- [netavark](https://github.com/containers/netavark) und [aardvark-dns](https://github.com/containers/aardvark-dns) (EN): Netz und DNS von Podman

## Kontrollfragen Tag 5

1. Nenne drei Unterschiede zwischen Podman und Docker.
2. Ein Kollege sagt: „Mein Podman-Container ist verschwunden.“ Was fragst du als Erstes?
3. Warum kann ein rootless Container nicht auf Port 80 lauschen?
4. Was ist der Infra-Container eines Pods?
5. Wie bringst du einen Container dazu, nach einem Neustart des Servers automatisch zu starten (Podman-Weg)?
6. Was spricht dafür, den Greenbone-Scanner rootless zu betreiben, und was muss man dafür vorbereiten?

## Tagesabschluss

- Eselsbrücken zu Tag 5 wiederholen (Kapitel [Eselsbrücken](eselsbruecken.md))

`systemctl --user stop kursweb`, Übungscontainer löschen, Tageslog, Snapshot `t5-podman`.
