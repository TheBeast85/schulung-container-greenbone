# Tag 4 – Container-Netzwerk & NAT, Scan-Ziel und Greenbone (OpenVAS) unter Docker

**Schritt 2** · System: VM1 `lab-docker`

## Lernziele

- Docker-Netzwerkmodi (bridge, eigene Netze, host, none) erklären und anwenden
- **NAT bei Docker** verstehen und im Regelwerk nachweisen: MASQUERADE (ausgehend) und DNAT (veröffentlichte Ports)
- wissen, warum veröffentlichte Ports **an firewalld vorbei** erreichbar sind, und Ports gezielt nur an `127.0.0.1` binden
- Container-zu-Container-Kommunikation über Netzgrenzen hinweg verstehen (Isolation zwischen Netzen)
- einen Dienst in einem **isolierten** Container-Netz (`--internal`) prüfen und ein Container-Netz per **Route** statt NAT vom Arbeitsplatz aus erreichen
- ein eigenes Scan-Ziel (Apache 2.4.49 + Redis 5) per Compose bauen und betreiben
- den Greenbone-Community-Stack unter Docker aufsetzen, per SSH-Tunnel erreichen und einen ersten Scan starten

## Zeitplan

| Zeit | Block |
|---|---|
| 09:00 | Wiederholung Tag 2/3 (Shell im Container, Compose, Pod vs. Container) |
| 09:15 | **Hands-on 1: Greenbone-Images ziehen und Stack starten** (läuft im Hintergrund, Feed lädt lange!) |
| 09:45 | Theorie: Docker-Netzwerk und NAT |
| 10:30 | Hands-on 2: Netzwerkmodi und Container-DNS |
| 11:15 | Hands-on 3: **NAT nachweisen** – MASQUERADE, DNAT, firewalld-Bypass · 3f: isoliert testen, Route statt NAT |
| 12:00 | Mittag |
| 13:00 | Hands-on 4: Scan-Ziel bauen und betreiben |
| 13:45 | Hands-on 5: Greenbone erkunden – Dienste, Logs, Feed-Status, SSH-Tunnel |
| 14:45 | Hands-on 6: Welche Ziel-Adresse kann der Scanner erreichen? |
| 15:30 | Hands-on 7: Erster Scan (falls Feed fertig) |
| 16:10 | Kontrollfragen, Snapshot `t4-greenbone-docker` |

---

## Hands-on 1 – Greenbone-Stack starten (zuerst, weil der Feed dauert)

> **Wozu?** Der Feed (Zehntausende Schwachstellentests) braucht Stunden, bis er geladen ist. Startet man morgens, ist er nachmittags für den ersten Scan bereit.
> **Was passiert?** Die offizielle Compose-Datei holen und gemeinsam lesen, rund 9 GB Images ziehen und den Stack mit über 20 Containern starten. Ein Alias `gb` spart danach Tipparbeit.
> **Erfolg erkennst du an:** `gb ps` listet die Dienste, und `gb logs ospd-openvas` zeigt „Loading VTs“.

Greenbone stellt die Community Edition als Compose-Datei bereit. Sie startet über 20 Container: Feed-Daten-Container, PostgreSQL, Redis, den Manager `gvmd`, den Scanner `ospd-openvas`/`openvasd`, die Weboberfläche `gsa`/`gsad` und einen `nginx` als Einstiegspunkt.

```bash
mkdir -p ~/greenbone-docker && cd ~/greenbone-docker  # Arbeitsordner für den Docker-Stack
curl -f -O -L https://greenbone.github.io/docs/latest/_static/compose.yaml  # -O: unter dem Namen aus der URL speichern, -L: Umleitungen folgen, -f: bei HTTP-Fehler abbrechen
less compose.yaml                     # gemeinsam lesen! Dienste, Volumes, Ports, cap_add
docker compose -p greenbone-community-edition pull      # mehrere GB, 5–20 min
docker compose -p greenbone-community-edition up -d     # alle Dienste im Hintergrund starten; -p legt den Projektnamen fest (Präfix aller Namen)
docker compose -p greenbone-community-edition ps        # Zustand aller Dienste des Projekts
```

Ein Alias spart Tipparbeit und Fehler (in `~/.bashrc` eintragen):

```bash
alias gb='docker compose -p greenbone-community-edition -f ~/greenbone-docker/compose.yaml'  # Kurzform: gb + Compose-Befehl, egal in welchem Ordner man steht
# danach: gb ps, gb logs -f gvmd, gb exec ...
```

Beim gemeinsamen Lesen der `compose.yaml` auf diese Stellen achten:

| Stelle | Bedeutung |
|---|---|
| `image: registry.community.greenbone.net/community/…` | eigene Registry von Greenbone, nicht Docker Hub |
| Dienste wie `vulnerability-tests`, `scap-data`, `notus-data` | **Daten-Container**: kopieren den Feed in Volumes und bleiben dann gesund stehen |
| `volumes:` am Ende | alle Daten liegen in benannten Volumes → `docker compose down` verliert nichts, `down -v` **alles** |
| `nginx` → `ports: 127.0.0.1:443:443`, `127.0.0.1:9392:9392` | Weboberfläche nur **lokal** auf der VM erreichbar (Sicherheitsentscheidung!) |
| `ospd-openvas` → `cap_add: NET_ADMIN, NET_RAW` | Scanner braucht Raw-Sockets (Ping, ARP, Portscan) |
| `depends_on: … condition: service_healthy` | Startreihenfolge |
| Sockets in Volumes (`gvmd_socket_vol`, `ospd_openvas_socket_vol`) | Dienste sprechen teils über Unix-Sockets statt über das Netz |

Jetzt läuft der Feed-Import im Hintergrund. Wir kommen in Hands-on 5 darauf zurück.

> **Ausblick Tag 6:** Dort legen wir die Oberfläche zusätzlich auf **TLS 1.3 mit Post-Quanten-Schlüsselaustausch** fest (`material/ansible/templates/compose.tls-pq.yaml.j2`, ausgerollt per Ansible). Die erzeugte Datei (`~/greenbone/compose.tls-pq.yaml` auf VM2) funktioniert unter Docker genauso: `docker compose -p greenbone-community-edition -f compose.yaml -f compose.tls-pq.yaml up -d`. Voraussetzung auf der VM ist die Kryptorichtlinie `DEFAULT:PQ` (Tag 1, SSH-Kasten), sonst erreichen `curl` und `openssl` auf VM1 die Oberfläche nicht mehr. Getestet mit Docker 29 und rootless Podman.

---

## Theorie – Docker-Netzwerk und NAT (45 min)

### Was Docker beim Start eines Containers im Netzwerk tut

```
                         Host (VM1)  192.168.56.10 / ens224        10.0.2.15 / ens192 (NAT → Internet)
 ┌─────────────────────────────────────────────────────────────────────────────────────────────┐
 │                                                                                             │
 │   ┌─ Netz-Namespace Container A ─┐       ┌──────── Linux-Bridge docker0 ────────┐            │
 │   │ eth0 172.17.0.2/16           │◄─veth─►│ 172.17.0.1 (Gateway der Container)   │            │
 │   │ default via 172.17.0.1       │       │                                      │            │
 │   └──────────────────────────────┘       └──────────────────────────────────────┘            │
 │                                                     │                                       │
 │                                    netfilter (nftables / iptables):                         │
 │                                    • ausgehend:  MASQUERADE 172.17.0.0/16 → Host-IP         │
 │                                    • eingehend:  DNAT Host:8080 → 172.17.0.2:80             │
 │                                    • FORWARD-Regeln + Isolation zwischen Docker-Netzen      │
 │                                    • net.ipv4.ip_forward = 1                                │
 └─────────────────────────────────────────────────────────────────────────────────────────────┘
```

1. Docker legt einen **Netzwerk-Namespace** für den Container an (eigene Schnittstellen, Routen, Ports).
2. Ein **veth-Paar** („virtuelles Kabel“) verbindet den Container mit einer **Linux-Bridge** (`docker0` bzw. `br-<id>` bei eigenen Netzen).
3. Der Container bekommt eine private IP (z. B. 172.17.0.2) und die Bridge als Gateway.
4. **Ausgehender Verkehr** (Container → Internet): Die Absenderadresse 172.17.0.2 wird durch die Host-IP ersetzt = **Source-NAT / MASQUERADE**. Sonst wüsste niemand im Netz, wohin die Antwort soll.
5. **Eingehender Verkehr** auf veröffentlichte Ports (`-p 8080:80`): Die Zieladresse Host:8080 wird auf Container:80 umgeschrieben = **Destination-NAT / DNAT** („Port-Forwarding“).
6. Docker schaltet **IP-Forwarding** im Kernel ein – der Host arbeitet als Router.

### Netzwerkmodi

| Modus | Befehl | Eigenschaft | Typischer Einsatz |
|---|---|---|---|
| Standard-Bridge | (kein `--network`) | Netz `bridge`/`docker0`, **kein DNS über Containernamen** | schnelle Tests |
| Eigenes Bridge-Netz | `docker network create x` | eingebautes **DNS** (Container-/Dienstnamen), isoliert von anderen Netzen | **Standard für Anwendungen**, Compose macht das automatisch |
| host | `--network host` | kein eigener Netz-Namespace, Container nutzt die Host-Schnittstellen direkt, **kein NAT**, `-p` wirkungslos | Performance, Netzwerk-Tools, manche Scanner |
| none | `--network none` | nur `lo` | maximale Isolation |
| container:X | `--network container:web1` | teilt Netz-Namespace eines anderen Containers | Debugging (Tag 2, netshoot), Prinzip des Pods |
| macvlan/ipvlan | `docker network create -d macvlan …` | Container bekommt eine **eigene IP im physischen Netz** | Container soll wie eigener Host im LAN erscheinen |

### Was bedeutet das für einen Schwachstellenscanner?

- Der Scanner (`ospd-openvas`/`openvas`) läuft **in einem Container hinter NAT**. Seine Pakete verlassen den Host mit der **Host-IP** als Absender. Das Ziel sieht also die VM, nicht den Container.
- Er kann alles erreichen, was der Host erreichen kann (über MASQUERADE) – **außer** Containern in anderen Docker-Netzen auf **demselben** Host (Isolation, Hands-on 6).
- `127.0.0.1` / `localhost` im Container ist **der Container selbst**, nicht der Host!
- Scans durch NAT funktionieren für TCP/UDP-Dienste gut. Funktionen, die Layer 2 brauchen (ARP-Erkennung, MAC-Adressen im Bericht), sehen nur die Bridge, nicht das echte LAN.

---

## Hands-on 2 – Netzwerkmodi und Container-DNS

> **Wozu?** Bevor wir NAT nachweisen, muss klar sein, wie ein Container überhaupt im Netz hängt: Namespace, veth-Kabel, Bridge. Und warum Container sich in eigenen Netzen über Namen finden, im Standardnetz aber nicht.
> **Was passiert?** Zwei Container im Standardnetz (kein DNS), dann in einem eigenen Netz (DNS über 127.0.0.11), dazu die Modi `host` und `none`. Auf dem Host sehen wir mit `ip` und `bridge` die Gegenstücke.
> **Erfolg erkennst du an:** `a1` erreicht `a2` im eigenen Netz per Name, und du kannst für `a1` Schnittstellen, IPs, Gateway und DNS-Server aufschreiben (Aufgabe 2.1).

```bash
docker network ls                           # bridge, host, none + greenbone-community-edition_default
ip -br addr | grep -E 'docker0|br-|veth'    # Bridges und veth-Enden auf dem Host
bridge link 2>/dev/null || ip link show master docker0  # welche Schnittstellen hängen an welcher Bridge?

# Standard-Bridge: kein DNS
docker run -d --name a1 docker.io/library/alpine:3.20 sleep infinity  # zwei Test-Container, die nur schlafen (sleep infinity hält sie am Leben)
docker run -d --name a2 docker.io/library/alpine:3.20 sleep infinity  # Container 2 im selben Standardnetz
docker exec a1 ping -c1 a2                  # bad address 'a2'
docker exec a1 ping -c1 $(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' a2)   # per IP geht es

# Eigenes Netz: DNS funktioniert
docker network create labnetz               # eigenes Netz anlegen (bekommt eigene Bridge br-… und eigenen DNS)
docker network connect labnetz a1           # laufenden Container zusätzlich ans Netz hängen
docker network connect labnetz a2           # ebenso den zweiten
docker exec a1 ping -c1 a2                  # jetzt aufgelöst
docker exec a1 cat /etc/resolv.conf         # nameserver 127.0.0.11 = Dockers eingebauter DNS
docker exec a1 ip addr                      # zwei Schnittstellen: eth0 (bridge) und eth1 (labnetz)
docker exec a1 ip route                     # Routing-Tabelle im Container: default via Gateway der Bridge

# host-Netz
docker run --rm --network host docker.io/library/alpine:3.20 ip addr   # die Schnittstellen der VM!

# none
docker run --rm --network none docker.io/library/alpine:3.20 ip addr   # nur lo
```

**Aufgabe 2.1:** Zeichne für `a1` auf: welche Schnittstellen, welche IPs, welches Gateway, welcher DNS-Server.

## Hands-on 3 – NAT nachweisen

> **Wozu?** Docker baut im Hintergrund Paketfilter- und NAT-Regeln. Wer sie sieht und versteht, kann erklären, was ein Scanner im Container „sieht“ und warum veröffentlichte Ports an firewalld vorbei offen sind.
> **Was passiert?** Wir lesen die Kernel-Einstellung `ip_forward`, finden die MASQUERADE- und DNAT-Regeln im Regelwerk, belegen sie mit `tcpdump` an zwei Schnittstellen, erleben den firewalld-Bypass und schließen mit Routing statt NAT (3f).
> **Erfolg erkennst du an:** Im Mitschnitt steht außen die Host-IP, innen die Container-IP; ein an `127.0.0.1` gebundener Port ist vom Arbeitsplatz nicht mehr erreichbar.

### 3a – IP-Forwarding

```bash
sysctl net.ipv4.ip_forward                  # = 1 (von Docker gesetzt)
```

### 3b – MASQUERADE (ausgehend)

```bash
sudo nft list ruleset | less                # Docker-Regeln suchen: Tabellen "ip nat" / "ip filter"
sudo iptables -t nat -L POSTROUTING -n -v   # (iptables-nft Ansicht, gleiche Regeln)
#  MASQUERADE  all  --  172.17.0.0/16  0.0.0.0/0
```

Beweis per Mitschnitt – der Container pingt ins Internet, auf der Außenschnittstelle steht die **Host-IP** als Absender:

```bash
# Terminal 1 – auf der NAT-Schnittstelle der VM (Name mit ip -br addr ermitteln):
sudo tcpdump -ni <nat-schnittstelle> icmp   # nur ICMP (Ping) mitschneiden; -n: keine Namensauflösung
# Terminal 2:
docker exec a1 ping -c2 1.1.1.1             # zwei Pings aus dem Container ins Internet
# Terminal 1 zeigt: <Host-IP> > 1.1.1.1 – nicht 172.17.0.x
# Gegenprobe auf der Bridge:
sudo tcpdump -ni docker0 icmp               # hier steht 172.17.0.x
```

### 3c – DNAT (veröffentlichte Ports)

```bash
docker run -d --name web-nat -p 8080:80 docker.io/library/nginx:1.27-alpine  # Port 8080 des Hosts auf Port 80 des Containers
sudo iptables -t nat -L DOCKER -n -v        # NAT-Tabelle, Kette DOCKER: hier steht die DNAT-Regel
#  DNAT  tcp  --  0.0.0.0/0  0.0.0.0/0  tcp dpt:8080 to:172.17.0.x:80
docker port web-nat                         # welche Ports sind veröffentlicht?
sudo ss -tlnp | grep 8080                   # docker-proxy (für Zugriffe über localhost)
```

Vom Arbeitsplatz im Browser: `http://192.168.56.10:8080` → erreichbar.

### 3d – Der firewalld-Bypass

```bash
sudo firewall-cmd --list-all                # Port 8080 ist NICHT freigegeben …
# … trotzdem ist er vom Arbeitsplatz aus erreichbar! Warum?
```

Erklärung: Das DNAT passiert in der **PREROUTING**-Kette, also **bevor** der Paketfilter entscheidet. Danach ist das Paket kein Paket „an den Host“ mehr (INPUT, wo firewalld filtert), sondern ein **weitergeleitetes** Paket an den Container (FORWARD), und dort erlaubt Docker es selbst. Docker legt in firewalld außerdem eine eigene Zone `docker` an:

```bash
sudo firewall-cmd --get-active-zones        # zone "docker" mit docker0 / br-…
```

**Konsequenz:** Wer einen Port mit `-p` veröffentlicht, macht ihn **für das ganze Netz** auf. Abhilfe:

```bash
docker rm -f web-nat                        # wieder entfernen
docker run -d --name web-nat -p 127.0.0.1:8080:80 docker.io/library/nginx:1.27-alpine  # diesmal nur an 127.0.0.1 binden
curl -s localhost:8080 | head -2            # lokal geht es
# Arbeitsplatz: http://192.168.56.10:8080 → keine Verbindung
docker rm -f web-nat                        # aufräumen
```

Genau deshalb bindet Greenbone seine Weboberfläche nur an `127.0.0.1` (Ports 443 und 9392). Weitere Möglichkeiten: bestimmte Schnittstellen-IP angeben (`-p 192.168.56.10:8080:80`), Regeln in der Kette `DOCKER-USER` (wird von Docker nie überschrieben) oder in `/etc/docker/daemon.json` `"ip": "127.0.0.1"` als Standard setzen.

### 3e – Kontrolle in einem Bild

```bash
docker network inspect bridge -f '{{range .Containers}}{{.Name}} {{.IPv4Address}}{{"\n"}}{{end}}'  # welche Container hängen am Standardnetz, mit welcher IP?
docker network inspect labnetz                  # alles zum Netz labnetz (Subnetz, Gateway, Container) als JSON
docker rm -f a1 a2 ; docker network rm labnetz  # Test-Container und Netz löschen
```

### 3f – Testseite isoliert prüfen, dann per Route vom Arbeitsplatz erreichen

> **Wozu?** In der Praxis prüft man einen neuen Dienst zuerst **isoliert**: Läuft er überhaupt? Erst danach macht man ihn erreichbar. So trennt man bei einem Fehler sauber zwischen „Dienst kaputt“ und „Netz oder Firewall versperrt“. Im zweiten Schritt sehen wir die Alternative zu NAT und Portweiterleitung: Der Arbeitsplatz bekommt eine **Route** ins Container-Netz, und die VM arbeitet als ganz normaler Router.
> **Was passiert?** (1) Wir legen ein Docker-Netz **ohne Weg nach draußen** an (`--internal`), starten darin die nginx-Testseite und rufen sie aus einem Nachbar-Container auf. (2) Wir legen ein zweites Netz im **routed-Modus** an (kein NAT), veröffentlichen nur Port 80 und setzen am Arbeitsplatz eine Route `172.31.0.0/24 → 192.168.56.10`. Dann öffnet der Browser die Container-IP direkt.
> **Was du dabei lernst:** wie Linux-Routing (`ip route`, `route add`, `ip_forward`), Docker-Netze (`--internal`, Gateway-Modus) und Dockers Paketfilter ineinandergreifen, und dass Docker auch ohne NAT nur **veröffentlichte** Ports durchlässt.
> **Erfolg erkennst du an:** Teil 1: Der Nachbar sieht die Testseite, das Internet ist unerreichbar. Teil 2: Der Browser am Arbeitsplatz zeigt `http://172.31.0.10`, und im nginx-Log steht die **IP des Arbeitsplatzes** (nicht die der VM).

**Teil 1 – isoliert im Container-Netz testen**

```bash
docker network create --internal --subnet 172.29.0.0/24 testnetz  # --internal: Netz ohne Weg nach draußen; --subnet: Adressbereich selbst festlegen
docker run -d --name testseite --network testnetz --ip 172.29.0.10 \
  -v ~/material/compose-demo/html:/usr/share/nginx/html:ro,z docker.io/library/nginx:1.27-alpine  # --ip: feste Adresse; ro,z: nur lesen, SELinux-Label teilbar

# Ein Nachbar-Container im SELBEN Netz ruft die Seite über den DNS-Namen auf:
docker run --rm --network testnetz docker.io/library/alpine:3.20 wget -qO- -T3 http://testseite  # Wegwerf-Container im selben Netz ruft die Seite per DNS-Namen ab (-T3: 3 s Zeitlimit)
#   <h1>Compose-Demo</h1>                     ← der Dienst funktioniert
docker run --rm --network testnetz docker.io/library/alpine:3.20 sh -c 'ip route; wget -qO- -T3 http://1.1.1.1 || echo "kein Weg nach draußen"'  # Routing-Tabelle zeigen und versuchen, ins Internet zu kommen
#   172.29.0.0/24 dev eth0 …                  ← KEINE default-Route: --internal gibt dem Netz kein Gateway nach draußen
#   kein Weg nach draußen
curl -s http://172.29.0.10 | head -1          # von der VM selbst: geht (der Host hängt an der Bridge)
docker network inspect testnetz -f 'Internal={{.Internal}}'      # Internal=true
```

Merke: `--internal` heißt „kein Ausgang“, nicht „unsichtbar für den eigenen Host“. Vom **Arbeitsplatz** aus ist `testseite` dagegen nicht erreichbar, auch nicht mit Route (siehe Teil 2, Gegenprobe).

**Teil 2 – Route statt NAT: vom Arbeitsplatz direkt in das Container-Netz**

Zuerst die Ausgangslage im Bild. Der Arbeitsplatz kennt das Netz `172.31.0.0/24` nicht und würde Pakete dorthin an sein Standard-Gateway (Internet-Router) schicken, wo sie verloren gehen. Er braucht also einen **Wegweiser**: „172.31.0.0/24 erreichst du über 192.168.56.10.“

```
 Arbeitsplatz 192.168.56.1                VM1 192.168.56.10  (ip_forward=1 → Router)
 ┌──────────────────────────┐            ┌──────────────────────────────────────────────────┐
 │ Route: 172.31.0.0/24     │  Labornetz │  ens224 ──► Dockers Filter: nur veröffentlichte  │
 │        via 192.168.56.10 ├───────────►│             Ports (hier 80) ──► br-… 172.31.0.1  │
 │ Browser http://172.31.0.10            │                          └─veth─► testseite-r    │
 └──────────────────────────┘            │                                   172.31.0.10:80 │
                                         └──────────────────────────────────────────────────┘
   kein NAT: nginx sieht als Absender 192.168.56.1, die Antwort geht über die VM zurück
```

Auf **VM1**:

```bash
docker network create --subnet 172.31.0.0/24 \
  -o com.docker.network.bridge.gateway_mode_ipv4=routed routednetz                                 # -o …gateway_mode_ipv4=routed: Docker routet statt NAT zu machen
docker run -d --name testseite-r  --network routednetz --ip 172.31.0.10 -p 0.0.0.0::80 \
  -v ~/material/compose-demo/html:/usr/share/nginx/html:ro,z docker.io/library/nginx:1.27-alpine   # Port 80 freigeben, aber ohne Host-Port (siehe Hinweis unten)
docker run -d --name testseite-zu --network routednetz --ip 172.31.0.11 \
  -v ~/material/compose-demo/html:/usr/share/nginx/html:ro,z docker.io/library/nginx:1.27-alpine   # nichts veröffentlicht

docker port testseite-r            # 80/tcp -> 0.0.0.0:     ← veröffentlicht, aber OHNE Host-Port: kein DNAT, keine Weiterleitung
sysctl net.ipv4.ip_forward         # 1 – die VM darf Pakete weiterreichen (Router)
ip route | grep 172.31             # 172.31.0.0/24 dev br-… – die VM kennt das Netz, weil die Bridge daran hängt
sudo iptables -t nat -S | grep 172.31 || echo "keine NAT-Regel für 172.31.0.0/24"   # routed = kein MASQUERADE
```

> `-p 0.0.0.0::80` heißt: Port 80 für IPv4 freigeben, ohne Host-Port. Im routed-Modus wird ein Host-Port ohnehin ignoriert. Ein einfaches `-p 80` ginge auch, würde aber zusätzlich einen IPv6-Port mit NAT anlegen, denn der routed-Modus gilt hier nur für IPv4.

Am **Arbeitsplatz** die Route setzen:

```powershell
# Windows: PowerShell "Als Administrator ausführen"
route add 172.31.0.0 mask 255.255.255.0 192.168.56.10  # Route zum Container-Netz über VM1 (gilt bis zum Neustart des Arbeitsplatzes)
route print -4 | findstr 172.31                 # die neue Route
tracert -d -h 2 172.31.0.10                     # 1. Hop: 192.168.56.10 (die VM), 2. Hop: das Ziel
```

```bash
# Linux-Arbeitsplatz:
sudo ip route add 172.31.0.0/24 via 192.168.56.10  # Route zum Container-Netz über VM1 (bis zum Neustart)
ip route get 172.31.0.10                        # 172.31.0.10 via 192.168.56.10 dev vboxnet0 …
```

Jetzt im **Browser** des Arbeitsplatzes: `http://172.31.0.10` → „Compose-Demo“. Gegenproben aus der PowerShell:

```powershell
Test-NetConnection 172.31.0.10 -Port 80         # TcpTestSucceeded : True   ← veröffentlicht
Test-NetConnection 172.31.0.11 -Port 80         # False                     ← nicht veröffentlicht: Docker filtert
Test-NetConnection 172.29.0.10 -Port 80         # False                     ← internes Netz, keine Route und kein Durchgang
```

Wer hat angefragt? Auf **VM1**:

```bash
docker logs testseite-r | tail -1               # 192.168.56.1 - - [...] "GET / HTTP/1.1" 200 …   ← die echte IP des Arbeitsplatzes
```

Zum Vergleich: Ein Container im **normalen** NAT-Netz (z. B. `ziel-web` aus Hands-on 4, `172.30.0.10`) bleibt auch mit Route unerreichbar. Docker lässt dort von außen nur den Weg über die Host-IP und den veröffentlichten Port zu (`192.168.56.10:8080`, DNAT aus 3c).

| Weg vom Arbeitsplatz | NAT-Netz (Standard) | routed-Netz |
|---|---|---|
| `Host-IP:Host-Port` (DNAT) | ✔ erreichbar | – (kein Host-Port) |
| Container-IP mit Route, Port veröffentlicht | ✘ blockiert | ✔ erreichbar |
| Container-IP mit Route, Port **nicht** veröffentlicht | ✘ blockiert | ✘ blockiert |
| Absender-IP, die der Container sieht | IP des Arbeitsplatzes (DNAT ändert nur das **Ziel**) | IP des Arbeitsplatzes |

> **Und firewalld?** Docker hängt seine Bridges in die firewalld-Zone `docker` und legt die Policy `docker-forwarding` an, die Weiterleitungen aus jeder Zone in die Zone `docker` erlaubt (`sudo firewall-cmd --info-policy docker-forwarding`). Welche Ports tatsächlich durchkommen, entscheidet danach Dockers eigener Filter: nur veröffentlichte. Kommt trotzdem nichts an, mitschneiden: `sudo tcpdump -ni any host 172.31.0.10`. Sieht man die Anfrage auf `ens224`, aber nicht auf `br-…`, filtert die VM; sieht man sie gar nicht, fehlt die Route am Arbeitsplatz.

> **Getestet (Dez. 2026)** mit Docker 29.9 in einem Nachbau: Der Arbeitsplatz war ein Container in einem eigenen Netz 192.168.56.0/24 mit Route, die VM der Docker-Host. Alle Ergebnisse dieser Tabelle und die Absender-IP im Log wurden so nachgemessen. Die Befehle `route add` (Windows) und `firewall-cmd --info-policy` auf RHEL 9 wurden nicht auf echter Hardware geprüft.

**Aufgabe 3.1:** Warum braucht der Arbeitsplatz eine Route, die VM aber nicht? Erkläre es mit der Ausgabe von `ip route` auf beiden Seiten.

**Aufgabe 3.2:** Veröffentliche bei `testseite-zu` nachträglich Port 80. Das geht nicht im laufenden Betrieb. Was musst du tun, und woran erkennst du den Erfolg am Arbeitsplatz?

**Aufräumen** (auch die Route, sonst führt sie morgen ins Leere):

```bash
docker rm -f testseite testseite-r testseite-zu ; docker network rm testnetz routednetz  # Test-Container und beide Netze entfernen
```

```powershell
route delete 172.31.0.0                          # Windows (Administrator)
# Linux: sudo ip route del 172.31.0.0/24
```

## Hands-on 4 – Scan-Ziel bauen und betreiben

> **Wozu?** Ein Scanner braucht ein Ziel, bei dem wir wissen, was er finden soll. So lässt sich der Bericht an Tag 7 überprüfen.
> **Was passiert?** Zwei absichtlich veraltete Dienste (Apache 2.4.49, Redis 5 ohne Passwort) aus einer Compose-Datei bauen und starten, die Versionen nachprüfen und vom Arbeitsplatz aus testen.
> **Erfolg erkennst du an:** `curl -sI http://localhost:8080` meldet `Apache/2.4.49`, und vom Arbeitsplatz sind 8080 und 6379 erreichbar.

Das Ziel besteht aus zwei absichtlich veralteten bzw. schlecht konfigurierten Diensten:

| Container | Software | erwartete Befunde (Beispiele) |
|---|---|---|
| `ziel-web` | Apache httpd **2.4.49** mit `ServerTokens Full` | mehrere CVEs von 2021 (u. a. CVE-2021-41773, CVE-2021-42013), Versionsangabe im Banner |
| `ziel-redis` | Redis **5.0.14** ohne Passwort, `protected-mode no` | Redis ohne Authentifizierung erreichbar, veraltete Version |

> ⚠️ Das Ziel nur im Labornetz betreiben. Die Ports 8080 und 6379 sind wegen des NAT-Verhaltens aus Hands-on 3 im **gesamten** Netz der VM erreichbar – das ist hier gewollt, damit VM2 an Tag 7 scannen kann.

```bash
cp -r ~/material/ziel ~/ziel && cd ~/ziel  # Ziel-Material kopieren (-r: rekursiv) und hineinwechseln
cat compose.yaml web/Dockerfile          # gemeinsam lesen
docker compose build                     # Images aus den Dockerfiles bauen (Apache 2.4.49 aus dem Quellcode, dauert)
docker compose up -d                     # Ziel-Container starten
docker compose ps                                    # beide laufen?
docker network inspect zielnetz -f '{{range .Containers}}{{.Name}} {{.IPv4Address}}{{"\n"}}{{end}}'  # IPs der Container im Zielnetz
curl -sI http://localhost:8080 | grep -i server      # Server: Apache/2.4.49 (Unix)
docker exec -it ziel-redis redis-cli INFO server | grep redis_version  # Redis-Version direkt im Container abfragen
```

Vom Arbeitsplatz aus:

- Browser: `http://192.168.56.10:8080`
- PowerShell: `Test-NetConnection 192.168.56.10 -Port 6379`

**Aufgabe 4.1:** Die beiden Ziel-Container haben **feste** IPs (`172.30.0.10/.11`). Wo ist das festgelegt? Was passiert, wenn du eine IP außerhalb des Subnetzes einträgst?

**Aufgabe 4.2:** Öffne eine Shell in `ziel-web`. Welche Shell gibt es? Wo liegt die Konfiguration? Finde die Zeile `ServerTokens`.

## Hands-on 5 – Greenbone erkunden

> **Wozu?** Bei 25 Containern muss man wissen, wo man hinschaut: Wer läuft, wer ist absichtlich beendet, wo steht der Feed, wie komme ich an die Oberfläche?
> **Was passiert?** Container nach Projekt filtern, Einmal-Jobs von Fehlern unterscheiden, Logs von Scanner und Manager lesen, Admin-Passwort per Befehl im Container setzen und die Oberfläche über einen SSH-Tunnel öffnen.
> **Erfolg erkennst du an:** Der Browser am Arbeitsplatz zeigt über `https://127.0.0.1:8443` die Greenbone-Anmeldung, und der Login als `admin` klappt.

### Den Überblick über ~25 Container behalten

> Wie diese Container zusammenarbeiten (Unix-Sockets, Netz, gemeinsame Volumes), behandeln wir ausführlich an Tag 6. Heute reicht: **Nur nginx hat einen veröffentlichten Port**, alle anderen reden intern miteinander.

```bash
gb ps --format 'table {{.Service}}\t{{.Status}}'  # Dienstname und Zustand je Dienst
docker ps --filter label=com.docker.compose.project=greenbone-community-edition --format 'table {{.Names}}\t{{.Status}}' | sort  # alle Container des Projekts, alphabetisch
docker ps -a --filter label=com.docker.compose.project=greenbone-community-edition --filter status=exited --format '{{.Names}} {{.Status}}'  # nur beendete Container des Projekts mit Exit-Code
```

Das ist normal: Einige Container sind **beendet** („Exited (0)“) – das sind Einmal-Jobs (z. B. `configure-openvas`, `gpg-data`, `pg-gvm-migrator`, `gvm-config`). „Exited“ mit einem Code ≠ 0 dagegen ist ein Fehler.

```bash
bash ~/material/scripts/container-uebersicht.sh  # Gesamtüberblick
docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}' | sort -k3 -h  # RAM-Verbrauch aller Container, nach der dritten Spalte (RAM) sortiert
```

### Logs lesen – wo steht der Feed?

```bash
gb logs -f ospd-openvas          # lädt die VTs (Vulnerability Tests) in Redis
#   … "Loading VTs. This might take a while"  →  "Finished loading VTs"
gb logs -f gvmd                   # übernimmt VTs, SCAP, CERT in die Datenbank
gb logs --since 10m gvmd | grep -iE 'error|fail|update'  # Meldungen der letzten 10 Minuten nach Fehlern und Updates durchsuchen
```

Die Feed-Übernahme dauert beim ersten Start 20 Minuten bis mehrere Stunden. Solange sind Scan-Konfigurationen und Portlisten in der Oberfläche teilweise leer.

### Admin-Passwort setzen (Shell-Befehl im Container!)

```bash
gb exec -u gvmd gvmd gvmd --user=admin --new-password='Labor-Greenbone-2026!'  # Passwort des Benutzers admin setzen (Befehl läuft im Container gvmd als Benutzer gvmd)
```

Aufgeschlüsselt: `gb exec` (= `docker compose … exec`) · `-u gvmd` (als Benutzer gvmd) · `gvmd` (Dienst) · `gvmd --user=admin --new-password=…` (Befehl im Container).

### Zugriff auf die Weboberfläche per SSH-Tunnel

`nginx` lauscht nur auf `127.0.0.1` der VM: auf **443 (HTTPS, eigentliche Oberfläche)** und auf **9392**, das nur auf `https://127.0.0.1:443/` weiterleitet. Erst selbst herausfinden lassen:

```bash
curl -sI http://127.0.0.1:9392/ | grep -iE '^(HTTP|location)'    # 301 → https://127.0.0.1:443/
curl -skI https://127.0.0.1/ | head -1                           # 200 (-k: selbstsigniertes Zertifikat)
```

Vom Arbeitsplatz aus baut der TN einen **SSH-Tunnel** auf den HTTPS-Port:

```powershell
ssh -L 8443:127.0.0.1:443 schulung@192.168.56.10  # -L lokaler Port:Ziel aus Sicht der VM:Zielport → Tunnel durch SSH
```

Dann im Browser des Arbeitsplatzes: **https://127.0.0.1:8443** → Zertifikatswarnung bestätigen (selbstsigniert, von `gvm-config` erzeugt) → Login `admin` / gesetztes Passwort.

```
Browser ──► 127.0.0.1:8443 (Arbeitsplatz) ══SSH-Verbindung Port 22══► VM1 ──► 127.0.0.1:443 ──DNAT──► nginx-Container :443
```

> Warum nicht `-L 9392:127.0.0.1:9392`? Der Browser würde zwar die Weiterleitung erhalten, aber auf `https://127.0.0.1:443/` **des Arbeitsplatzes** landen, wohin kein Tunnel führt. Weiterleitungen beim Tunneln immer mitdenken!

Erklären: Ein Tunnel ist eine sichere Alternative zum Öffnen des Ports, weil nur wer sich per SSH anmelden kann, die Oberfläche erreicht.

### Feed-Status in der Oberfläche

**Administration → Feed Status**: Alle Einträge (NVT, SCAP, CERT, GVMD_DATA) müssen „Current“ zeigen, bevor Scan-Konfigurationen wie „Full and fast“ vollständig sind. „Update in progress…“ → warten (in der Zwischenzeit Hands-on 6).

## Hands-on 6 – Welche Ziel-Adresse kann der Scanner erreichen?

> **Wozu?** Ein Scanner im Container ist an Netzgrenzen gebunden. Wer die falsche Zieladresse einträgt, bekommt einen leeren Bericht und hält das Ziel für sicher.
> **Was passiert?** Aus dem Scanner-Container heraus drei Adressen des Ziels prüfen (Container-IP im anderen Netz, localhost, Host-IP mit Port), das Ergebnis mit den Isolationsregeln von Docker begründen und als Bonus den Scanner ins Zielnetz hängen.
> **Erfolg erkennst du an:** Du kannst für A, B und C sagen, ob „offen“ oder „zu“ herauskommt, und die Regel zeigen, die A blockiert.

Der Scanner steckt im Container `ospd-openvas` im Netz `greenbone-community-edition_default`. Das Ziel steckt im Netz `zielnetz`. Wir testen aus dem Scanner-Container heraus (Werkzeuge im Container prüfen: `bash`/`sh`?):

```bash
SCANNER=$(docker ps --filter name=ospd-openvas --format '{{.Names}}')            # Namen des Scanner-Containers in einer Variable merken
docker exec -it $SCANNER bash                                                    # Shell im Scanner-Container
  # (falls curl fehlt: bash-Builtin /dev/tcp verwenden)
  timeout 3 bash -c '</dev/tcp/172.30.0.10/80'    && echo "offen" || echo "zu"   # A: Container-IP im anderen Netz
  timeout 3 bash -c '</dev/tcp/127.0.0.1/8080'    && echo "offen" || echo "zu"   # B: localhost
  timeout 3 bash -c '</dev/tcp/192.168.56.10/8080' && echo "offen" || echo "zu"  # C: Host-IP + veröffentlichter Port
  exit                                                                           # zurück auf die VM
```

| Variante | Ergebnis | Begründung |
|---|---|---|
| A: `172.30.0.10:80` | **zu** | Docker isoliert verschiedene Bridge-Netze voneinander (DROP-Regeln je Bridge in der Kette `DOCKER`) |
| B: `127.0.0.1:8080` | **zu** | localhost ist der Scanner-Container selbst |
| C: `192.168.56.10:8080` | **offen** | Weg über die Host-IP und das DNAT des veröffentlichten Ports |

Bonus-Variante D – Scanner zusätzlich in das Zielnetz hängen:

```bash
docker network connect zielnetz $SCANNER        # Scanner zusätzlich ins Zielnetz hängen
docker exec $SCANNER bash -c 'timeout 3 bash -c "</dev/tcp/172.30.0.10/80" && echo offen'  # jetzt ist die Container-IP erreichbar
docker network disconnect zielnetz $SCANNER     # wieder abhängen (Ausgangszustand)
```

Nachweis der Isolationsregeln:

```bash
sudo iptables -S DOCKER | grep DROP                            # Regeln der Kette DOCKER als Befehle, nur die DROP-Regeln
#   -A DOCKER ! -i br-dcd8c17410ac -o br-dcd8c17410ac -j DROP
#   = in eine Bridge darf nur Verkehr, der aus DERSELBEN Bridge kommt (Docker ≥ 28;
#     ältere Versionen nutzten dafür die Ketten DOCKER-ISOLATION-STAGE-1/-2)
docker network inspect zielnetz -f '{{.Id}}' | cut -c1-12      # die ersten 12 Zeichen = br-<id>
```

**Diskussion:** Was ist für einen realistischen Scan besser – über die Host-IP (C) oder direkt im Container-Netz (D)? (C entspricht dem, was ein Angreifer aus dem Netz sieht: nur veröffentlichte Ports. D sieht alle Ports des Containers, auch nicht veröffentlichte.)

## Hands-on 7 – Erster Scan (wenn der Feed fertig ist)

> **Wozu?** Einmal den ganzen Weg gehen: Ziel anlegen, Aufgabe anlegen, scannen, Bericht öffnen. Damit sind die Begriffe für Tag 7 bekannt.
> **Was passiert?** In der Oberfläche Ziel und Aufgabe anlegen, den Scan starten und ihn gleichzeitig in den Scanner-Logs und mit `docker stats` beobachten.
> **Erfolg erkennst du an:** Die Aufgabe steht auf `Done`, und der Bericht enthält Befunde zu Apache und Redis.

Dieser Scan dient dem Kennenlernen. Der „offizielle“ Abschluss-Scan läuft an Tag 7 über Podman.

1. **Configuration → Targets → New Target** (Sternsymbol)
   - Name: `ziel-vm1-docker`, Hosts: `192.168.56.10`
   - Port List: „All IANA assigned TCP“
   - Alive Test: „Scan Config Default“ (oder „Consider Alive“, falls ICMP blockiert ist)
2. **Scans → Tasks → New Task**: Name `erster-scan`, Target `ziel-vm1-docker`, Scan Config „Full and fast“, Scanner „OpenVAS Default“ → Speichern
3. In der Liste auf **Start** (Play-Symbol) klicken. Status: Requested → Queued → 1 % … → Done (10–40 Minuten)
4. Währenddessen auf der Kommandozeile beobachten:

```bash
gb logs -f ospd-openvas | grep -iE 'start|finish|192.168'  # Scanner-Log live, nur Zeilen zu Start, Ende und Ziel
docker stats --no-stream | grep -iE 'openvas|redis|gvmd'  # Momentaufnahme der Ressourcen der Greenbone-Container
```

Falls der Feed noch nicht fertig ist: Ziel und Aufgabe trotzdem anlegen, Scan am Morgen von Tag 5 starten.

---

## Weiterlesen

Öffentliche Quellen zum Vertiefen (DE = Deutsch, EN = Englisch):

- [Docker: Netzwerk-Überblick](https://docs.docker.com/engine/network/) (EN): Netzwerkmodi, veröffentlichte Ports, DNS
- [Bridge-Netzwerke](https://docs.docker.com/engine/network/drivers/bridge/) (EN): Standard- vs. eigenes Netz, Container-DNS
- [Docker, Paketfilter und Firewalls](https://docs.docker.com/engine/network/packet-filtering-firewalls/) (EN): NAT-Regeln, `DOCKER-USER`, warum firewalld umgangen wird
- [nftables-Wiki](https://wiki.nftables.org/wiki-nftables/index.php/Main_Page) (EN): Tabellen, Ketten, NAT im Linux-Kernel
- [Greenbone Community Containers](https://greenbone.github.io/docs/latest/22.4/container/index.html) (EN): offizielle Anleitung, Quelle unserer `compose.yaml`
- [Greenbone: Fehlerbehebung Container](https://greenbone.github.io/docs/latest/22.4/container/troubleshooting.html) (EN): bekannte Probleme und Lösungen
- [Apache httpd: Sicherheitslücken in 2.4](https://httpd.apache.org/security/vulnerabilities_24.html) (EN): offizielle Liste, u. a. zur Version 2.4.49 unseres Ziels
- [Docker Engine Security](https://docs.docker.com/engine/security/) (EN): Namespaces, Capabilities, Angriffsfläche des Daemons

## Kontrollfragen Tag 4

1. Was ist der Unterschied zwischen MASQUERADE und DNAT? Wann wird was bei Docker verwendet?
2. Warum ist ein mit `-p 8080:80` veröffentlichter Port erreichbar, obwohl firewalld ihn nicht freigibt? Wie verhinderst du das?
3. Ein Container im Netz `A` erreicht einen Container im Netz `B` auf demselben Host nicht. Nenne zwei Lösungen.
4. Warum scannt man im Container mit `127.0.0.1` nicht den Host?
5. Welche Absender-IP sieht das Ziel, wenn der Greenbone-Scanner unter Docker scannt?
6. Wie setzt du das Admin-Passwort von Greenbone? Was bedeuten die einzelnen Teile des Befehls?
7. Warum sind manche Greenbone-Container „Exited (0)“ und das ist in Ordnung?

## Tagesabschluss

- Eselsbrücken zu Tag 4 wiederholen (Kapitel [Eselsbrücken](eselsbruecken.md))
- Ziel-Container **laufen lassen** (`restart: unless-stopped` → sie starten auch nach einem Neustart wieder)
- Greenbone-Stack unter Docker stoppen, um RAM zu sparen: `gb stop` (Daten bleiben in den Volumes)
- Tageslog, Snapshot `t4-greenbone-docker`
