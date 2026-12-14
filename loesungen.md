# Lösungen (für den Trainer)

## Tag 1

**Aufgabe 4.1:** `grep -E '9392|443/tcp' /etc/services`

**Aufgabe 6.1:**
```bash
sudo dnf -y install httpd
sudo systemctl enable --now httpd
curl http://localhost
sudo systemctl disable --now httpd
```

**Aufgabe 7.1:** `ip route get 8.8.8.8` zeigt die NAT-Schnittstelle (die mit dem Default-Gateway). Die Host-Only-Karte hat kein Gateway und ist nur für 192.168.56.0/24 zuständig.

**Kontrollfragen**
1. `>` überschreibt die Datei, `>>` hängt an.
2. Besitzer: lesen+schreiben, Gruppe: lesen, andere: nichts.
3. `sudo ss -tlnp | grep ':22 '`
4. `sudo systemctl enable --now <dienst>`
5. `journalctl -u <dienst>` bzw. `systemctl status <dienst>`
6. Der Router (Hypervisor) ersetzt die private Absenderadresse der VM durch seine eigene. Antworten kommen an den Router, der sie anhand seiner Tabelle an die VM zurückgibt.
7. SELinux ist eine zweite Verteidigungslinie. Ohne SELinux kann ein kompromittierter Dienst (oder Container) alles, was sein Benutzer darf. Fehler lassen sich fast immer mit richtigen Labels (`:Z`, `chcon`, `semanage`) beheben.

## Tag 2

**Aufgabe 2.1:** Fehler `Bind for 0.0.0.0:8081 failed: port is already allocated`. Ein Host-Port kann nur einmal vergeben werden; der Container wird erzeugt, aber nicht gestartet (in `docker ps -a` als „Created“ sichtbar).

**Aufgabe 3.1:** Nein. Die Änderung lag in der beschreibbaren Schicht des Containers, die mit `docker rm` gelöscht wird. Lösung: Volume / Bind-Mount oder Änderung ins Image (Dockerfile).

**Aufgabe 4.1:** Nur die Schritte ab `COPY index.html` werden neu gebaut. `FROM` und alle Schritte davor kommen aus dem Cache. Deshalb gehören selten geänderte Schritte nach oben ins Dockerfile.

**Aufgabe 7.1:**
```bash
cd ~/uebung/tag2/compose-demo && docker compose up -d
docker compose exec cache redis-cli set kurs docker
docker compose down            # ohne -v
docker compose up -d
docker compose exec cache redis-cli get kurs     # "docker"
docker ps -a --filter label=kurs.tag=2 --format 'table {{.Names}}\t{{.Status}}'
```

**Kontrollfragen**
1. Image = unveränderliche Vorlage, Container = laufende Instanz mit beschreibbarer Schicht.
2. Die beschreibbare Schicht gehört zum Container. Abhilfe: Volumes.
3. `sh` versuchen. Gibt es keine Shell: `logs`, `inspect`, `cp`, Debug-Container mit `--network/--pid container:x`.
4. `run -it` erzeugt einen neuen Container, `exec -it` betritt einen laufenden.
5. Host-Port 8080 wird auf Container-Port 80 weitergeleitet (DNAT).
6. SELinux erlaubt `container_t` nur Zugriff auf `container_file_t`. `:Z` setzt das Label um.
7. `docker compose ls`, Label `com.docker.compose.project`, Containername `<projekt>-<dienst>-<n>`.
8. Wer den Docker-Socket nutzen darf, kann Container mit `-v /:/host --privileged` starten und damit root auf dem Host werden.

## Tag 3

**Aufgabe 3.1:** Neue Pods hängen in `ErrImagePull`/`ImagePullBackOff`. Das Deployment ersetzt alte Pods erst, wenn neue bereit sind (`maxUnavailable`), daher laufen die alten weiter. `kubectl rollout undo deployment/web`.

**Fehlersuche-Parcours (06-kaputt.yaml)**

| Pod | Symptom | Ursache | Korrektur |
|---|---|---|---|
| kaputt-1 | `ImagePullBackOff` | Tippfehler `ngnix` | `docker.io/library/nginx:1.27` |
| kaputt-2 | `CrashLoopBackOff`, `kubectl logs --previous` zeigt die Meldung | Programm beendet sich mit Exit 1 | Befehl korrigieren, z. B. `sleep infinity` |
| kaputt-3 | `OOMKilled` in `describe` (Last State) | 200 MB Belegung bei 64 Mi Limit | Limit auf `256Mi` erhöhen oder Programm reparieren |

Vorgehen: `kubectl delete pod --all -n parcours`, YAML korrigieren, `kubectl apply -f 06-kaputt.yaml`.

**Kontrollfragen**
1. Ein Pod ist eine Hülle für 1..n Container mit gemeinsamer IP und gemeinsamen Volumes; er ist die kleinste Einheit, die Kubernetes plant.
2. Der ReplicaSet-Controller stellt fest, dass Ist (2) ≠ Soll (3), und erzeugt sofort einen neuen Pod.
3. `kubectl exec -it duo -c helfer -- sh`
4. Pod-IPs ändern sich bei jedem Neustart. Ein Service bietet einen stabilen Namen und eine stabile IP und verteilt die Last.
5. ClusterIP ist nur im Cluster erreichbar. NodePort öffnet zusätzlich einen Port (30000–32767) auf jedem Node für Zugriffe von außen.
6. k3s nutzt ein eigenes containerd, nicht dockerd. Ansehen mit `sudo k3s crictl ps`.
7. `kubectl describe pod x` (Events), `kubectl logs x [--previous]`, `kubectl get events`.

## Tag 4

**Aufgabe 2.1 (Beispiel):** `eth0 172.17.0.2/16` (bridge), `eth1 172.18.0.2/16` (labnetz), Default-Gateway über das zuerst verbundene Netz, DNS `127.0.0.11`.

**Aufgabe 4.1:** In `compose.yaml` unter `networks: zielnetz: ipv4_address` und das Subnetz unter `ipam`. Eine IP außerhalb des Subnetzes führt beim Start zu einem Fehler („no configured subnet contains IP address“ o. Ä.).

**Aufgabe 4.2:** Das Image basiert auf Debian, `bash` ist vorhanden. Konfiguration: `/usr/local/apache2/conf/httpd.conf`, `grep -n ServerTokens /usr/local/apache2/conf/httpd.conf`.

**Kontrollfragen**
1. MASQUERADE ändert die **Absender**adresse (ausgehend, Container → außen). DNAT ändert die **Ziel**adresse (eingehend, Host-Port → Container).
2. DNAT erfolgt in PREROUTING, danach läuft das Paket durch FORWARD (Docker-Regeln), nicht durch INPUT (firewalld-Zone). Abhilfe: an `127.0.0.1` oder eine bestimmte IP binden, Regeln in `DOCKER-USER`.
3. `docker network connect B containerA`, beide Dienste in dasselbe Netz legen oder über veröffentlichte Ports / die Host-IP gehen.
4. Jeder Container hat einen eigenen Netz-Namespace mit eigenem `lo`.
5. Die IP des Docker-Hosts (MASQUERADE), hier 192.168.56.10 bzw. bei VM2 192.168.56.20.
6. `docker compose … exec -u gvmd gvmd gvmd --user=admin --new-password=…`: im Dienst `gvmd` als Linux-Benutzer `gvmd` das Programm `gvmd` mit den Optionen ausführen.
7. Es sind Einmal-Aufgaben (Feed kopieren, Konfiguration erzeugen, Datenbank migrieren), die nach Erfolg mit 0 enden.

## Tag 5

**Abschlussübung**
```bash
cd ~/material/ziel/web
podman build -t localhost/lab-ziel-web:test .
podman run -d --name ziel-test -p 8180:80 localhost/lab-ziel-web:test
podman exec -it ziel-test bash -c 'httpd -v'
podman ps --format 'table {{.Names}}\t{{.Image}}\t{{.Ports}}'
podman rm -f ziel-test ; podman rmi localhost/lab-ziel-web:test
```

**Kontrollfragen**
1. Kein Daemon, rootless als Standard, Pods, systemd/Quadlet, `kube play`, von Red Hat unterstützt.
2. „Hast du ihn mit `sudo` gestartet oder ohne?“ und „Als welcher Benutzer?“
3. Ports < 1024 sind privilegiert (`net.ipv4.ip_unprivileged_port_start=1024`); ein normaler Benutzer darf sie nicht binden.
4. Ein kleiner Platzhalter-Container (`pause`), der die gemeinsamen Namespaces des Pods hält, damit die anderen Container unabhängig neu starten können.
5. Quadlet-Datei `.container` in `~/.config/containers/systemd/` bzw. `/etc/containers/systemd/`, `systemctl daemon-reload`, `[Install] WantedBy=…`, bei Benutzerdiensten `loginctl enable-linger`.
6. Der Scanner braucht Raw-Sockets/Capabilities und Port 443. Netzwerkverhalten und Ergebnisse sind über eine echte Bridge mit NAT verlässlicher als über die pasta-Schicht im Benutzerraum.

## Tag 6

**Aufgabe 5.1 (firewalld und Podman):** Ja, dieselbe Falle wie bei Docker. Ein rootful Container mit `-p 8099:80` ist von VM1 aus erreichbar (HTTP 200), obwohl `firewall-cmd --list-ports` leer ist. netavark schreibt eigene DNAT-Regeln (`NETAVARK-HOSTPORT-DNAT` in der Tabelle `ip nat`), die vor der Zonenprüfung von firewalld greifen. Abhilfe wie bei Docker: an `127.0.0.1` oder eine bestimmte IP binden.

**Aufgabe 4.1:** Typisch (im Test): redis-server ~400 MB, gvmd und pg-gvm je ~200 MB im Leerlauf, während der Feed-Übernahme und bei Scans deutlich mehr. Daher 8 GB als Untergrenze.

**Aufgabe 4b.2 (was fällt aus, wenn ein Container steht?):**

| Container steht | Folge |
|---|---|
| `nginx` | Oberfläche nicht erreichbar. gvmd, Scanner und laufende Scans arbeiten weiter, `gvm-tools` funktioniert (spricht direkt mit dem gvmd-Socket). |
| `gsad` | Oberfläche lädt noch (nginx liefert die Dateien), Login und alle Daten schlagen fehl. Scans laufen weiter. |
| `gvmd` | Nichts geht mehr über Oberfläche und `gvm-tools`, Zeitpläne starten nicht. Der Scanner arbeitet zunächst weiter, aber niemand holt die Ergebnisse ab; der Bericht ist danach oft unvollständig. |
| `pg-gvm` | gvmd kann nichts lesen und schreiben, Oberfläche zeigt Fehler. Dank Restart-Policy starten beide neu, sobald PostgreSQL wieder da ist. |
| `ospd-openvas` | Oberfläche und Berichte funktionieren, aber laufende Scans brechen ab und neue lassen sich nicht starten (Scanner nicht erreichbar). |
| `redis-server` | Der Scanner verliert seine Wissensbasis: laufende Scans brechen ab, ospd-openvas kann keine VTs laden. |

**Aufgabe 4b.3:** Sie reden über Unix-Sockets in gemeinsamen Volumes. Ein Volume liegt im Dateisystem **eines** Hosts, eine andere VM sieht den Socket nicht. Für eine Verteilung müsste ospd-openvas per TCP (OSP über TLS) erreichbar gemacht und in gvmd als Scanner mit Host und Port eingetragen werden.

**Kontrollfrage 8:** Unix-Socket in einem gemeinsamen Volume (gsad → gvmd über `/run/gvmd/gvmd.sock`), Netz mit DNS-Namen (nginx → `gsad:9392`), gemeinsame Dateien im Volume (Feed-Container → `vt_data_vol` → ospd-openvas). Nur nginx braucht einen Port, weil nur die Oberfläche von außen erreichbar sein muss. Alles andere läuft intern, und was nicht veröffentlicht ist, kann von außen nicht angegriffen werden.

## Tag 6 und Tag 7

Siehe die Erwartungswerte direkt in den Tagesdateien (Abschnitte „Erwartetes Ergebnis“) sowie die Musterlösung der Abschlussprüfung in `tag-7-scan-und-abschluss.md`, Anhang.
