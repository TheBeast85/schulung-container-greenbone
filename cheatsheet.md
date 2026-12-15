# Spickzettel – Linux · Docker · Podman · Kubernetes · Greenbone

> **Zum Ausdrucken für die TN:** `handout/spickzettel.pdf` (zwei A4-Seiten: Tastatur & Terminal, Befehle). Die Quelle `handout/spickzettel.html` lässt sich im Browser öffnen und mit *Drucken → A4* neu erzeugen.

**So liest du die Befehle:** `# …` erklärt den Befehl (wird nicht ausgeführt) · `#   …` in einer eigenen Zeile zeigt die erwartete Ausgabe · `<…>` ist ein Platzhalter · `\` am Zeilenende: Befehl geht weiter · `|` reicht die Ausgabe weiter · `2>/dev/null` wirft Fehlermeldungen weg · `&&` nur bei Erfolg · `$(…)` setzt die Ausgabe eines Befehls ein.

## 1. Linux-Grundbefehle

| Zweck | Befehl |
|---|---|
| Wo bin ich / was liegt hier | `pwd`, `ls -la` |
| Datei lesen / blättern / live | `cat`, `less`, `tail -f` |
| Suchen in Dateien / nach Dateien | `grep -ri text /pfad`, `find / -name "*.conf"` |
| Rechte / Besitzer | `chmod 640 datei`, `chown user:gruppe datei` |
| Pakete | `dnf install/remove/search/provides`, `rpm -qa` |
| Dienste | `systemctl status/start/stop/restart/enable --now dienst` |
| Logs | `journalctl -u dienst -f`, `journalctl -p err -b` |
| Prozesse | `ps aux`, `top`, `kill PID` |
| Netzwerk | `ip -br addr`, `ip route`, `ss -tulpn`, `ping`, `dig` |
| Firewall | `firewall-cmd --list-all`, `--permanent --add-port=…`, `--reload` |
| SELinux | `getenforce`, `ls -Z`, `ausearch -m avc -ts recent` |
| NAT-/Paketfilter-Regeln | `sudo nft list ruleset`, `sudo iptables -t nat -L -n -v` |
| Mitschnitt | `sudo tcpdump -ni <if> port 80` |
| Speicher / RAM / CPU | `df -h`, `free -h`, `nproc` |

## 2. Docker ↔ Podman ↔ Kubernetes

| Aufgabe | Docker | Podman | Kubernetes (kubectl) |
|---|---|---|---|
| laufende Container | `docker ps` | `podman ps` (`sudo podman ps` für root!) | `kubectl get pods` |
| alle, auch gestoppte | `docker ps -a` | `podman ps -a` | – |
| alles im System | `docker ps -a` | `podman ps -a --pod` | `kubectl get pods -A -o wide` |
| starten | `docker run -d --name x -p 8080:80 img` | `podman run -d --name x -p 8080:80 img` | `kubectl run x --image=img` / `kubectl apply -f x.yaml` |
| **Shell im laufenden Container** | `docker exec -it x bash` (oder `sh`) | `podman exec -it x bash` | `kubectl exec -it x -- bash` (`-c container`) |
| als root in den Container | `docker exec -it -u root x bash` | `podman exec -it -u root x bash` | (securityContext) |
| neuer Container mit Shell | `docker run -it --rm img bash` | `podman run -it --rm img bash` | `kubectl run t -it --rm --image=img -- sh` |
| Logs | `docker logs -f --tail 50 x` | `podman logs -f x` | `kubectl logs -f x` (`--previous`) |
| Details | `docker inspect x` | `podman inspect x` | `kubectl describe pod x` |
| stoppen / löschen | `docker stop x` / `docker rm -f x` | `podman stop x` / `podman rm -f x` | `kubectl delete pod x` |
| Dateien kopieren | `docker cp x:/pfad .` | `podman cp x:/pfad .` | `kubectl cp x:/pfad .` |
| Ressourcen live | `docker stats` | `podman stats` | `kubectl top pods` |
| Image bauen | `docker build -t name:tag .` | `podman build -t name:tag .` | (Image extern bauen) |
| Images | `docker images` | `podman images` | – |
| Netze | `docker network ls/inspect` | `podman network ls/inspect` | `kubectl get svc,endpoints` |
| Volumes | `docker volume ls` | `podman volume ls` (`export`/`import`) | `kubectl get pvc` |
| Ports eines Containers | `docker port x` | `podman port x` | `kubectl get svc` |
| Ereignisse | `docker events` | `podman events` | `kubectl get events --sort-by=.lastTimestamp` |
| Platzbedarf / Aufräumen | `docker system df` / `prune` | `podman system df` / `prune` | – |
| Compose | `docker compose up -d / ps / logs / exec / down` | `podman compose …` | – |
| Kubernetes-YAML | – | `podman kube generate/play/down` | `kubectl apply/delete -f` |
| Autostart | `--restart unless-stopped` | Quadlet `.container` + `systemctl` | Deployment |

**Keine bash im Container?** → `sh`, `/bin/sh`, `ash` probieren. Keine Shell überhaupt → `logs`, `inspect`, `cp` oder Debug-Container: `docker run -it --rm --network container:x --pid container:x nicolaka/netshoot`.

## 3. Skalieren – mehrere Instanzen

| Aufgabe | Docker / Podman Compose | Kubernetes |
|---|---|---|
| Dienst auf 3 Instanzen | `docker compose up -d --scale app=3` | `kubectl scale deployment web --replicas=3` |
| dauerhaft in der Datei | `deploy:` → `replicas: 3` | `spec.replicas: 3` |
| Instanz fällt aus | bleibt weg bis zum nächsten `up` | wird sofort ersetzt |
| Last verteilen | Container-DNS liefert alle IPs (`nslookup app`), Verteiler davor | Service |
| automatisch nach Last | – | `kubectl autoscale deployment web --min=2 --max=10 --cpu-percent=70` |

Grenzen: Ein fester Host-Port (`"8090:80"`) passt nur zu **einer** Instanz (Fehler „port is already allocated“) → Verteiler davor, Port-Bereich `"8091-8093:80"` oder nur `"80"` (`docker compose port --index 2 app 80` zeigt den Zufallsport). **Zustandsbehaftete** Dienste (Datenbank, redis, Greenbone-Scanner) brauchen eigene Daten, Sockets und Sperren je Instanz.

**Greenbone skalieren** (Tag 7, Hands-on 6):

```bash
# zweiter OpenVAS-Scanner mit eigenem redis am selben gvmd (auf VM1, Playbook-Variable)
ansible-playbook greenbone-podman.yml --tags benutzer -e gb_scanner2=true
# auf VM2 prüfen
gb ps --format 'table {{.Service}}\t{{.Status}}' | grep -E 'ospd|redis'   # ospd-openvas-2, redis-server-2
gb exec -T -u gvmd gvmd gvmd --get-scanners 2>/dev/null               # zwei OpenVAS-Scanner
gb exec -T -u gvmd gvmd gvmd --verify-scanner=<UUID> 2>/dev/null      # "Scanner version: OpenVAS …"
# von Hand (ohne Ansible): dritte Compose-Datei + Anmeldung bei gvmd
gb exec -T -u gvmd gvmd gvmd --create-scanner="OpenVAS Scanner 2" --scanner-type=OpenVAS \
   --scanner-host=/run/ospd/ospd-openvas-2.sock --no-default-certs
# zweite, getrennte Instanz: anderer Projektname, nginx auf 127.0.0.1:8444
podman compose -p greenbone-test -f compose.yaml -f compose.tls-pq.yaml -f compose.instanz2.yaml config   # erst trocken
```

Nicht `--scale ospd-openvas=2`: Beide Kopien würden Socket, PID-Datei und redis teilen. Ohne `-p` trifft Compose immer Instanz 1 (Name aus der ersten Zeile der `compose.yaml`).

## 4. Den Überblick behalten

```bash
# Tabellen mit genau den Spalten, die man braucht
docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'
podman ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}\t{{.PodName}}'

# Filtern
docker ps -a --filter status=exited
docker ps --filter name=greenbone
docker ps --filter label=com.docker.compose.project=greenbone-community-edition
docker ps --filter health=unhealthy

# Compose-Projekte
docker compose ls ;  docker compose -p <projekt> ps

# Container je Projekt zählen
docker ps -a --format '{{.Label "com.docker.compose.project"}}' | sort | uniq -c

# Alles auf einen Blick (Docker + Podman rootless + rootful + k8s)
bash ~/material/scripts/container-uebersicht.sh [namensfilter]
```

Regeln:
1. **Sprechende Namen** (`--name`, Compose-Projektnamen), keine Zufallsnamen.
2. **Labels** setzen (`kurs.rolle=scan-ziel`) und danach filtern.
3. Pro Anwendung **ein Compose-Projekt** bzw. ein Pod.
4. Bei Podman immer fragen: **root oder Benutzer?**
5. Einmal-Container (Exit 0) von Fehlern (Exit ≠ 0) unterscheiden.
6. Grafisch: **Cockpit** (`https://<host>:9090` → Podman containers).
7. Regelmäßig `system df` und `prune` – aber **Volumes nur bewusst löschen**.

## 5. Netzwerk und NAT

| Begriff | Bedeutung | Nachweis |
|---|---|---|
| Bridge `docker0` / `br-…` / `podman0` | virtueller Switch für Container | `ip -br addr`, `bridge link` |
| veth | virtuelles Kabel Container ↔ Bridge | `ip link` |
| MASQUERADE (SNAT) | Container → außen: Absender wird Host-IP | `iptables -t nat -L POSTROUTING -n -v` |
| DNAT | Host-Port → Container-Port (`-p 8080:80`) | `iptables -t nat -L DOCKER -n -v`, `nft list ruleset` |
| `-p 127.0.0.1:9392:9392` | nur lokal erreichbar | `ss -tlnp` |
| Container-DNS | nur in eigenen Netzen, `127.0.0.11` (Docker) / aardvark-dns (Podman) | `cat /etc/resolv.conf` im Container |
| `localhost` im Container | **der Container selbst** | – |
| Netz-Isolation | Container in verschiedenen Netzen erreichen sich nicht | `docker network connect` als Ausweg |
| firewalld + Docker | veröffentlichte Ports umgehen firewalld | `DOCKER-USER`-Kette, an 127.0.0.1 binden |
| rootless Podman | pasta, keine Ports < 1024, eingeschränkte Raw-Sockets | `podman info` |
| `--internal` | Container-Netz **ohne Weg nach draußen**, Container untereinander per DNS | `docker network create --internal testnetz` |
| routed statt NAT | kein NAT, nur **veröffentlichte** Ports direkt unter der Container-IP erreichbar (`-p 80`, Host-Port wird ignoriert) | `docker network create -o com.docker.network.bridge.gateway_mode_ipv4=routed …` |
| Route am Arbeitsplatz | Container-Netz über die VM erreichen | Windows (Admin): `route add 172.31.0.0 mask 255.255.255.0 192.168.56.10` · Linux: `sudo ip route add 172.31.0.0/24 via 192.168.56.10` |

SSH-Tunnel zur Greenbone-Oberfläche (nginx lauscht auf 127.0.0.1:443, Port 9392 leitet nur dorthin um): `ssh -L 8443:127.0.0.1:443 schulung@<vm>` → Browser `https://127.0.0.1:8443`

## 6. Greenbone Community Edition

```bash
# Alias (Docker)
alias gb='docker compose -p greenbone-community-edition -f ~/greenbone-docker/compose.yaml'
# Alias (Podman, rootless – OHNE sudo)
alias gb='podman compose -p greenbone-community-edition -f ~/greenbone/compose.yaml -f ~/greenbone/compose.tls-pq.yaml'
#   (zweite Datei: TLS 1.3 + Post-Quanten, Tag 6; ruft das docker-compose-Plugin auf, das über den podman.socket des Benutzers mit Podman spricht, siehe Tag 6)

gb pull                     # Images/Feed holen
gb up -d                    # starten
gb ps                       # Status
gb logs -f ospd-openvas     # auf "Finished loading VTs" warten
gb logs -f gvmd             # Feed-Übernahme in die Datenbank
gb exec -u gvmd gvmd gvmd --user=admin --new-password='…'   # Admin-Passwort
gb exec -u gvmd gvmd gvmd --get-users                         # Benutzer anzeigen
gb stop / gb start          # anhalten / fortsetzen
gb down                     # Container weg, Daten bleiben
gb down -v                  # ⚠️ ALLES weg inkl. Datenbank und Feed
```

**Ansible** (Tag 6, auf VM1 im Ordner `~/material/ansible`):

```bash
ansible greenbone -m ping                                   # erreicht Ansible VM2? (SSH + Python → "pong")
ansible greenbone -a 'uptime'                               # Ad-hoc-Befehl, mit -b -K als root
ansible-playbook greenbone-podman.yml --syntax-check
ansible-playbook greenbone-podman.yml -K --check --diff     # Probelauf: was WÜRDE sich ändern?
ansible-playbook greenbone-podman.yml -K                    # ausführen; 2. Lauf: changed=0 (idempotent)
ansible-playbook greenbone-podman.yml --tags benutzer       # nur der Benutzer-Teil (ohne sudo)
ansible-playbook greenbone-podman.yml --tags benutzer -e gb_tls_groups=X25519MLKEM768:X25519   # Variable für einen Lauf
```

**Rootless-Betrieb** (Tag 6): Benutzerdienste mit `systemctl --user …` und `journalctl --user …`, Daten unter `~/.local/share/containers`, Autostart braucht `loginctl enable-linger`. Ein Blick „durch die Brille“ des Benutzer-Namespace: `podman unshare ls -ln <pfad>`, Netz: `podman unshare --rootless-netns ip -br addr`.

**Post-Quanten-Kryptografie** (Tag 1 und 6):

```bash
update-crypto-policies --show                         # RHEL: DEFAULT oder DEFAULT:PQ
sudo update-crypto-policies --set DEFAULT:PQ          # hybride PQ-Verfahren systemweit erlauben
ssh -v user@host exit 2>&1 | grep 'kex: algorithm'    # mlkem768x25519-sha256 = quantensicher
openssl s_client -connect 127.0.0.1:443 </dev/null 2>&1 | grep 'Negotiated TLS1.3 group'   # X25519MLKEM768
openssl s_client -connect 127.0.0.1:443 -tls1_2 </dev/null 2>&1 | grep -o 'alert protocol version'
# nginx: ssl_protocols TLSv1.3;  ssl_ecdh_curve X25519MLKEM768;   (Greenbone: compose.tls-pq.yaml)
```

**Feed-Update** (kein Knopf in der Oberfläche!):

```bash
GMP_PASSWORD='…' bash ~/greenbone/feed-update.sh               # empfohlen, prüft alles selbst (ohne sudo)
# von Hand:
DATA="vulnerability-tests notus-data scap-data cert-bund-data dfn-cert-data data-objects report-formats gpg-data"
gb pull $DATA && gb up -d --no-deps $DATA
gb logs ospd-openvas | grep -E 'Loading VTs|Finished loading VTs' | tail -1   # muss "Finished" sein
gb restart ospd-openvas openvasd                                 # lädt neue VTs; gvmd übernimmt danach selbst
```

`gvm-tools` immer mit `gb run --rm --no-deps gvm-tools …` starten.

Weboberfläche: **Administration → Feed Status** (alles „Current“?) · **Configuration → Targets / Port Lists / Scan Configs** · **Scans → Tasks / Reports / Results**

## 7. Fehlersuche-Reihenfolge

1. `ps -a` – läuft der Container? Exit-Code?
2. `logs` – was sagt der Prozess?
3. `inspect` / `describe` – Konfiguration, Mounts, Netz, Events
4. `exec -it … sh` – von innen nachsehen (`/dev/tcp`, `cat`, `env`)
5. Host: `ss -tlnp`, `nft list ruleset`, `firewall-cmd --list-all`, `ausearch -m avc`, `journalctl`
6. Ressourcen: `stats`, `free -h`, `df -h` (OOM? Platte voll?)

## 8. Tastenkürzel (deutsche Tastatur)

**Sonderzeichen:** `|` AltGr+< · `~` AltGr++ dann Leertaste · `\` AltGr+ß · `{ }` AltGr+7/0 · `[ ]` AltGr+8/9 · `@` AltGr+Q · `>` Umschalt+< · `$` Umschalt+4 · `'` Umschalt+# · `"` Umschalt+2. Tippt die VM-Konsole `z` statt `y`, ist US-Layout aktiv: `sudo localectl set-keymap de-nodeadkeys`.

| Wo | Kopieren | Einfügen |
|---|---|---|
| Linux-Terminal (GNOME, Konsole) | Strg+Umschalt+C | Strg+Umschalt+V, oder markieren + mittlere Maustaste |
| Windows Terminal / PowerShell | markieren + Strg+C | Strg+V oder Rechtsklick |
| PuTTY, MobaXterm | markieren (kopiert sofort) | Rechtsklick |
| Browser, Cockpit | Strg+C | Strg+V |

⚠️ Im Terminal ist Strg+C ohne Markierung **Abbrechen**, nicht Kopieren.

| Taste | Wirkung |
|---|---|
| Tab · Tab Tab | vervollständigen (auch Container- und Dienstnamen) · alle Möglichkeiten |
| ↑ / Strg+R | frühere Befehle / Verlauf durchsuchen |
| Strg+A / Strg+E · Strg+W · Strg+U | Zeilenanfang / -ende · Wort löschen · bis Anfang löschen |
| Alt+. | letztes Argument des vorigen Befehls |
| Strg+L · Strg+C · Strg+D | Bildschirm leeren · abbrechen · Shell beenden (= `exit`) |
| `exit` / Strg+D in `exec -it` | Container-Shell verlassen, Container läuft weiter |
| Strg+P, Strg+Q | von `run -it` / `attach` lösen, ohne zu stoppen |
| Strg+C in `logs -f`, `stats`, `watch` | nur das Mitlesen beenden · ⚠️ in `attach` stoppt es den Container |
| Windows Terminal: Strg+Umschalt+T · Strg+Tab · Strg+Alt+1…9 | neuer Tab · nächster Tab · Tab Nummer |
| Windows Terminal: Alt+Umschalt++ / Alt+Umschalt+- · Alt+Pfeil | Fenster teilen nebeneinander / untereinander · Bereich wechseln |
| GNOME Terminal: Strg+Umschalt+T · Strg+Bild↓/↑ · Alt+1…9 | neuer Tab · Tab wechseln · Tab Nummer |
| tmux (`tmux new -s gb`): Strg+B, dann c · n/p · % · " · d | neues Fenster · weiter/zurück · teilen · teilen · abkoppeln (`tmux attach -t gb`) |
| less: Leertaste · /wort · n · q | blättern · suchen · nächster Treffer · beenden |
| nano: Strg+O · Strg+X — vim: i · Esc · `:wq` · `:q!` | speichern · beenden — schreiben · Befehlsmodus · speichern+beenden · ohne Speichern |
| VirtualBox: rechte Strg · VMware: Strg+Alt · Hyper-V: Strg+Alt+← | Maus und Tastatur aus dem VM-Fenster freigeben |

Zwischen Containern springen: ein Terminal-Tab (oder tmux-Fenster) je VM bzw. Container-Shell; `docker exec -it <Tab>` ergänzt den Namen; `podman exec -it -l sh` nimmt den zuletzt gestarteten Container; `gb exec <dienst> sh` im Greenbone-Projekt. VM1 = `docker`, VM2 = `podman` – und dort sind `podman` und `sudo podman` zwei getrennte Welten.

**Merkhilfen** zu den wichtigsten Befehlen: Kapitel [Eselsbrücken](eselsbruecken.md).
