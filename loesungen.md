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
9. Compose startet zwei weitere Container desselben Dienstes (`<projekt>-app-2`, `-3`). Ohne `--scale` gilt beim nächsten `up` wieder die Anzahl aus der Datei (1), die zusätzlichen werden entfernt. Dauerhaft: `deploy: replicas: 3`.
10. Ein Host-Port kann nur von einem Prozess belegt werden („port is already allocated“). Auswege: kein Host-Port und ein Verteiler davor, ein Port-Bereich (`"8091-8093:80"`), oder nur der Container-Port (`"80"`, Docker wählt einen Zufallsport).
11. Zustandslos: merkt sich lokal nichts (Webserver mit fester Seite), beliebig vervielfachbar. Zustandsbehaftet: hat Daten, Sockets oder Sperren (Datenbank, redis, Greenbone-Scanner). Kopien teilen sich sonst Dateien oder arbeiten auf getrennten Daten → jede Instanz braucht eigene Daten, oder die Software muss Mehrfachbetrieb können.

**Aufgabe 6b.1:** `seq 1 20` erzeugt die Zahlen 1 bis 20, die Schleife ruft 20-mal die Seite ab, `grep` behält nur die Zeile mit dem Hostnamen, `sort` legt gleiche Zeilen nebeneinander, `uniq -c` zählt sie. Ergebnis: fünf verschiedene Hostnamen, grob gleich oft (im Test 5/5/2/6/2), weil der DNS die Reihenfolge der IPs mischt.

**Aufgabe 6b.2:** Eine `whoami`-Instanz braucht rund 5 MB RAM, die VM könnte also Hunderte tragen. Ein Greenbone-Scanner braucht mit seinem redis schon im Leerlauf rund 0,5 GB und beim Scannen deutlich mehr; dazu kommen gvmd und PostgreSQL. Beim Skalieren entscheidet der Speicherbedarf **je Instanz**.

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

**Aufgabe 3.1 (Route):** Die VM hängt mit ihrer Bridge `br-…` (172.31.0.1) selbst am Netz 172.31.0.0/24, `ip route` zeigt dort `172.31.0.0/24 dev br-… scope link`: direkt angeschlossen. Der Arbeitsplatz kennt nur sein Labornetz und sein Standard-Gateway; ohne eigene Route ginge 172.31.0.10 zum Internet-Router und verschwände. Mit `route add … 192.168.56.10` (Windows) bzw. `ip route add … via 192.168.56.10` weiß er, dass die VM der nächste Hop ist. Die VM leitet weiter, weil `net.ipv4.ip_forward=1` ist. Die Antwort findet den Weg zurück, weil der Container die VM (172.31.0.1) als Gateway hat und die VM das Labornetz direkt kennt.

**Aufgabe 3.2:** Veröffentlichte Ports lassen sich an einem laufenden Container nicht ändern. Container löschen und mit `-p 0.0.0.0::80` neu starten (`docker rm -f testseite-zu`, dann den `docker run`-Befehl mit `-p` und gleicher `--ip`). Erfolg: `docker port testseite-zu` zeigt `80/tcp -> 0.0.0.0:`, am Arbeitsplatz meldet `Test-NetConnection 172.31.0.11 -Port 80` jetzt `True`, und `docker logs testseite-zu` zeigt die IP des Arbeitsplatzes.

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
6. Gewinn: kein root im Betrieb, ein Ausbruch aus dem Container landet als unprivilegierte UID auf dem Host, firewalld gilt für veröffentlichte Ports. Preis: einmalige Admin-Schritte (Linger, Port 443 per sysctl, Platz in `/home`), und die Raw-Pakete des Scanners laufen durch pasta. Für einzelne Ziele ist das unkritisch, beim Scannen ganzer Netze mit TCP-Alive-Tests erscheinen nicht vorhandene Hosts als erreichbar.

## Tag 6

**Aufgabe 5.1 (firewalld und rootless Podman):** Nein, rootless gibt es die Falle nicht. Vor der Freigabe ist Port 8099 von VM1 aus nicht erreichbar (curl bricht ab, Code 000), nach `firewall-cmd --add-port=8099/tcp` antwortet nginx mit 200. Grund: Rootless darf Podman keine NAT-Regeln im Host schreiben. Der veröffentlichte Port ist ein ganz normaler Socket des Prozesses `pasta` (bzw. `rootlessport` bei Compose-Netzen), und für den gelten die Regeln von firewalld wie für jeden anderen Dienst. Zum Vergleich: Ein **rootful** Container wäre wie bei Docker trotz leerer Freigabeliste erreichbar, weil netavark DNAT-Regeln vor der Zonenprüfung einträgt.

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

**Kontrollfrage 5:** Die IP von VM2 (192.168.56.20). Rootless baut **pasta** die Verbindung als normaler Prozess von VM2 aus auf; die Container-IP 10.89.0.x verlässt den Netz-Namespace des Benutzers nie.

**Kontrollfrage 6:** Benutzerdienst `greenbone-compose.service` in `~/.config/systemd/user/` mit `systemctl --user enable`, dazu `podman.socket` des Benutzers aktiviert und – entscheidend – `loginctl enable-linger schulung`, damit der Benutzer-systemd beim Booten ohne Anmeldung startet. Alle drei legt das Playbook an (Linger im Admin-Teil, Socket und Dienst im Benutzer-Teil).

**Kontrollfrage 9:** (1) `loginctl enable-linger`, sonst laufen Benutzerdienste nur während einer Anmeldung. (2) `net.ipv4.ip_unprivileged_port_start=443`, weil nginx auf Port 443 lauscht und Ports unter 1024 sonst root vorbehalten sind. (3) Genug Platz in `/home` (rund 35 GB), weil Images und Volumes rootless unter `~/.local/share/containers` liegen. Dazu kommt die Paketinstallation (`docker-compose-plugin`), die immer root braucht.

**Kontrollfrage 10:** Die Raw-Pakete des Scanners laufen über pasta. Pasta beantwortet einen SYN an eine nicht vergebene IP mit RST, der Scanner hält den Host deshalb für erreichbar. Bei einem Netzbereich entstehen so Phantom-Hosts; ICMP Ping verhält sich korrekt.

**Aufgabe 6.1 (Rückfall):** Mit `X25519MLKEM768:X25519` handelt ein moderner Client weiterhin `X25519MLKEM768` aus (der Server bevorzugt das erste Verfahren der Liste), ein Client mit `-groups X25519` kommt jetzt klassisch durch (`openssl s_client -connect 127.0.0.1:443 -groups X25519 </dev/null 2>&1 | grep 'Peer Temp Key'` → `Peer Temp Key: X25519, 253 bits`; streng: `alert handshake failure`). Sinnvoll in der Produktion während der Umstellung, wenn unbekannte oder alte Clients zugreifen und man messen will, wie viele schon hybrid können. Nicht sinnvoll, wenn alle Clients bekannt und aktuell sind oder die Daten lange vertraulich bleiben müssen: dann streng.

**Kontrollfrage 11:** Angreifer schneiden verschlüsselten Verkehr heute mit und entschlüsseln ihn, sobald ein Quantencomputer verfügbar ist. Dafür reicht es, den Schlüsselaustausch nachträglich zu brechen. Eine Signatur dagegen müsste im Moment des Verbindungsaufbaus gefälscht werden, das geht nachträglich nicht. Deshalb zuerst den Schlüsselaustausch umstellen (hybrid), Signaturen und Zertifikate folgen, sobald die PKI so weit ist.

**Kontrollfrage 12:** `ssl_protocols TLSv1.3` lässt nur TLS 1.3 zu, `ssl_ecdh_curve X25519MLKEM768` nur den hybriden Schlüsselaustausch. Nachweis: `openssl s_client -connect 127.0.0.1:443` zeigt `Negotiated TLS1.3 group: X25519MLKEM768`; mit `-tls1_2` kommt `alert protocol version`, mit `-groups X25519` `alert handshake failure`. Im Browser: Entwicklertools → Security → Connection.

**Aufgabe 1.1 (Ansible liest nur):** „UID-Bereich … vorhanden?“, „Freien Platz unter /home ermitteln“, „Aktuelle Kryptorichtlinie lesen“ und „Aktuellen Wert von net.ipv4.ip_unprivileged_port_start lesen“. Das Modul `command` weiß nicht, ob ein Befehl etwas verändert, und meldet deshalb immer `changed`. Ohne `changed_when: false` stünde auch beim zweiten Lauf nie `changed=0` im Ergebnis, und man könnte echte Änderungen nicht mehr von bloßem Lesen unterscheiden. `check_mode: false` sorgt dafür, dass diese Lesebefehle auch im Probelauf laufen, sonst fehlten den folgenden Tasks die Werte.

**Aufgabe 2.1 (Drift):** Der Diff zeigt die Handänderung als `before` und den Wert aus der Variable als `after`. Beim echten Lauf meldet der Task „Ergänzung compose.tls-pq.yaml aus den Variablen erzeugen“ `changed`, und deshalb läuft der Handler „Stack aktualisieren“ (`podman compose up -d`). Compose erzeugt nginx-tls-pq und nginx neu, danach gilt wieder `X25519MLKEM768`. Lehre: Auf einer Maschine, die Ansible verwaltet, ist die Handänderung nur bis zum nächsten Lauf gültig. Änderungen gehören ins Playbook (und in Git), sonst entsteht **Konfigurationsdrift**, und der nächste Lauf dreht sie stillschweigend zurück.

**Kontrollfrage 13:** Idempotent heißt: Ein Lauf auf einer Maschine im Soll-Zustand ändert nichts. Erkennbar am `PLAY RECAP … changed=0` beim zweiten Lauf. Die Module prüfen zuerst den Ist-Zustand (Paket da? Datei gleich? Dienst aktiv?) und handeln nur bei Abweichung.

**Kontrollfrage 14:** Der Admin-Teil braucht root (Pakete, `/etc`, Linger, Kryptorichtlinie), der Betrieb des Stacks gerade **nicht**. Mit `become: true` im Benutzer-Teil liefe alles als root: Der Stack landete in der root-Welt unter `/var/lib/containers`, `~` wäre `/root`, die Benutzerunits und der Socket von `schulung` blieben leer. Das wäre genau die „Zwei Schränke“-Falle aus Tag 5, diesmal automatisiert.

**Kontrollfrage 15:** In der Variable `gb_tls_groups` im Playbook (dauerhaft, mit Git-Commit) oder für einen einzelnen Lauf mit `-e gb_tls_groups=X25519MLKEM768:X25519`. Eine Änderung direkt in der Datei auf VM2 überschreibt der nächste Playbook-Lauf (Aufgabe 2.1), und niemand kann nachvollziehen, wer wann warum etwas geändert hat.

## Tag 6 und Tag 7

**Tag 7, Aufgabe 6.1:** Doppelt: `ospd-openvas`(-2) und `redis-server`(-2). Einmal: alles andere. `gvmd` bleibt einzeln, weil es ein Gehirn mit einer Datenbank ist und beliebig viele Scanner ansteuern kann. `redis-server` gibt es doppelt, weil jeder Scanner seinen VT-Cache und die Daten laufender Scans dort ablegt; zwei Scanner in einem redis würden sich die Datenbanken streitig machen. `vulnerability-tests` bleibt einzeln: Es liefert nur Dateien in `vt_data_vol`, die beide Scanner lesend nutzen.

**Tag 7, Aufgabe 6.2:** Erst die Aufgaben, die Scanner 2 nutzen, auf `OpenVAS Default` umstellen (geht nur, solange sie nicht laufen) oder löschen; dann den Scanner-Eintrag mit `gvmd --delete-scanner=<UUID>` entfernen; zuletzt `gb_scanner2: false` im Playbook und einen Lauf mit `--tags benutzer` (entfernt `compose.scanner2.yaml`, der Handler räumt `ospd-openvas-2` und `redis-server-2` mit `--remove-orphans` ab). Lehre: Die Kommandozeile von gvmd prüft keine Abhängigkeiten, sie ist ein Admin-Werkzeug. Vorher nachsehen, was davon abhängt (`<get_tasks/>`, Spalte Scanner in der Oberfläche).

**Tag 7, Aufgabe 6.3:** Ein Unix-Socket ist eine Datei im Dateisystem eines Hosts. Auf einer anderen VM gibt es kein gemeinsames Volume, also braucht es eine Netzverbindung: OSP über **TCP mit TLS** und gegenseitiger Prüfung per Zertifikat (`gvmd --create-scanner=… --scanner-host=<IP> --scanner-port=<Port> --scanner-ca-pub=… --scanner-key-pub=… --scanner-key-priv=…`), auf dem Scanner `ospd-openvas` mit `--port`/`--bind-address` und Zertifikat statt `--unix-socket`. Genau so arbeiten die „Sensoren“ der kommerziellen Greenbone-Version.

**Tag 7, Aufgabe 6.4:** `whoami` und das nginx-Deployment sind zustandslos: Jede Kopie ist gleich, keine teilt Dateien mit einer anderen. Der Scanner ist zustandsbehaftet (redis-Datenbank, Socket- und PID-Datei im gemeinsamen Volume), und gvmd muss jeden Scanner einzeln kennen. Deshalb braucht jede Kopie eigene Daten, einen eigenen Namen und einen Eintrag in gvmd.

**Tag 7, Prüfungsfrage 10:** Vertikal (mehr CPU/RAM, mehr gleichzeitige Hosts je Aufgabe): billig, aber durch eine VM begrenzt. Zweiter Scanner: wenig Platz, ~0,5 GB RAM im Leerlauf, eine Oberfläche, Aufgaben auf beide verteilen; gvmd und die Datenbank bleiben der gemeinsame Engpass. Zweite Instanz: komplett getrennt (eigene Benutzer, eigene Berichte), aber ~25–30 GB Platz und mehrere GB RAM zusätzlich, eigener Feed, eigene Pflege.

Siehe die Erwartungswerte direkt in den Tagesdateien (Abschnitte „Erwartetes Ergebnis“) sowie die Musterlösung der Abschlussprüfung in `tag-7-scan-und-abschluss.md`, Anhang.
