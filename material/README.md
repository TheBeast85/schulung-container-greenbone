# Begleitmaterial

Auf die VMs kopieren (vom Arbeitsplatz aus, im Ordner der Schulung):

```bash
scp -r material schulung@192.168.56.10:~/     # VM1, Tag 2
scp -r material schulung@192.168.56.20:~/     # VM2, Tag 5
```

| Pfad | Tag | Inhalt |
|---|---|---|
| `compose-demo/` | 2, 5 | nginx + redis + Werkzeug-Container, Compose-Grundlagen |
| `skalieren/` | 2 | Skalier-Beispiel: Dienst `app` (whoami) mehrfach starten, nginx-Verteiler `lb` davor (`nginx.conf`) |
| `k8s/01…06-*.yaml` | 3, 5 | Pod, Zwei-Container-Pod, Deployment, Services, ConfigMap/Secret, Fehlersuche-Parcours |
| `ziel/` | 4, 7 | **absichtlich veraltetes Scan-Ziel** (Apache 2.4.49, Redis 5 ohne Passwort) + `compose.patch.yaml` für den Re-Scan |
| `podman/kursweb.container` | 5 | Quadlet-Beispiel (systemd-Autostart) |
| `greenbone/gb-status.sh` | 6, 7 | Kurzstatus des Greenbone-Stacks (Docker oder rootless Podman, ohne sudo) |
| `greenbone/feed-update.sh` | 7 | Feed-Update mit Schutzprüfungen (lädt Scanner gerade? übernimmt gvmd noch?), als Besitzer des Stacks ohne sudo |
| `greenbone/greenbone-feed-update.service/.timer` | 7 | Bonus: tägliches automatisches Feed-Update um 03:00 (systemd-Benutzerunits, rootless) |
| `greenbone/compose.scanner2.yaml` | 7 | Ergänzung: **zweiter OpenVAS-Scanner** (`ospd-openvas-2` mit eigenem `redis-server-2`) am selben gvmd; ausgerollt per Playbook-Variable `gb_scanner2` |
| `greenbone/compose.instanz2.yaml` | 7 | Ergänzung für eine **zweite, getrennte Greenbone-Instanz** (eigener Projektname, nginx auf `127.0.0.1:8444`) |
| `ansible/greenbone-podman.yml` | 6 | **Playbook**: richtet VM2 von VM1 aus ein (Admin-Teil mit sudo, Benutzer-Teil rootless) und rollt den Greenbone-Stack mit seinen Eigenschaften als Variablen aus (Tag 7: `gb_scanner2` für einen zweiten Scanner) |
| `ansible/inventory.ini`, `ansible/ansible.cfg` | 6 | Inventar (Gruppe `greenbone` = VM2) und Einstellungen, gelten beim Aufruf in diesem Ordner |
| `ansible/templates/compose.tls-pq.yaml.j2` | 6 | Vorlage der Ergänzung zur offiziellen Compose-Datei: Oberfläche nur mit TLS 1.3 und Post-Quanten-Schlüsselaustausch `X25519MLKEM768` (Variablen `gb_tls_protocols`, `gb_tls_groups`) |
| `ansible/templates/greenbone-compose.service.j2` | 6 | Vorlage des Autostarts als systemd-Benutzerdienst (rootless) |
| `scripts/container-uebersicht.sh` | ab 2 | Überblick über alle Container (Docker, Podman root + Benutzer, Kubernetes) |

⚠️ `ziel/` nur im isolierten Labornetz betreiben und nach der Schulung entfernen.

**Getestet (Dez. 2026)** – alle sieben Tage auf zwei VMs mit **Rocky Linux 9.9** (binärkompatibel zu RHEL 9, 4 vCPU / 12 GB / 80 GB, SELinux Enforcing, firewalld aktiv), Labornetz 192.168.56.0/24:
- Tag 1–4 auf VM1: Docker CE 29.10, k3s v1.37, Greenbone-Compose unter Docker, Ziel-Container, NAT-Nachweise, SSH-Tunnel zur Oberfläche
- Tag 5 auf VM2: Podman 5.8 (rootless/rootful, Pods, Quadlet inkl. Reboot, Cockpit)
- Tag 6–7 auf VM2: Greenbone (gvmd 26.46) **rootless als Benutzer ohne sudo** mit `docker-compose-plugin` 5.8 über den `podman.socket` des Benutzers; SSH-Tunnel mit Login; Autostart als Benutzerdienst inkl. Reboot; Feed-Update von Hand, per Skript und per Benutzer-Timer; firewalld-Verhalten; Erreichbarkeit des Ziels und Raw-Socket-Proben (ICMP, SYN) aus dem Scanner-Container
- TLS 1.3 mit Post-Quanten-Schlüsselaustausch (`compose.tls-pq.yaml`) auf VM2 rootless: Kryptorichtlinie `DEFAULT:PQ`, `X25519MLKEM768` ausgehandelt, TLS 1.2 und rein klassischer Austausch abgelehnt, Rückfall-Variante (Aufgabe 6.1), Login, Reboot mit Autostart, Feed-Skript mit beiden Compose-Dateien; Browser Chromium 143 und Firefox 144 über den SSH-Tunnel
- Ziel, Portliste und Aufgabe per GMP angelegt (auch rootless), Befunde ohne Ausnutzung nachgeprüft; **der Scan selbst wurde nicht ausgeführt**
- nicht getestet: grafische RHEL-Installation (Cloud-Image verwendet), `subscription-manager`, Bedienung der Oberfläche im Browser über Laden und Login hinaus, Safari und Edge
- Ansible-Playbook (Dez. 2026, ansible-core 2.14 auf Rocky 9 als Steuerknoten, Rocky 9 mit systemd als VM2 in einem Container nachgebaut): Admin-Teil komplett, Benutzer-Teil bis einschließlich Autostart-Dienst, zweiter Lauf `changed=0`, `--check --diff` mit `-e gb_tls_groups=…`, `--tags benutzer` einzeln. **Nicht** im Nachbau testbar: Images ziehen und Stack starten (rootless Podman braucht eine echte VM) – diese Schritte entsprechen den von Hand getesteten Befehlen `gb pull` / `gb up -d`
- podman-compose 1.5.0: gvmd scheitert an Volume-Rechten – reproduzierbar, siehe Tag 6, Hands-on 3
- Skalieren (Dez. 2026, Docker 29 mit Compose-Plugin): `skalieren/` mit `--scale app=3/5`, Verteilung über nginx, Ausfall und Wiederherstellung, Port-Konflikt in der Compose-Demo, Port-Bereich und Zufallsport. Zweiter Scanner (`compose.scanner2.yaml`) in einem eigenen Testprojekt neben zwei laufenden Greenbone-Stacks: beide Scanner laden ihre VTs in den eigenen redis, `--create-scanner` (nur mit `--no-default-certs`) und `--verify-scanner`, zwei Scans **gleichzeitig** auf beiden Scannern bis „Done“, `feed-update.sh` startet beide neu und wartet auf beide, `gb-status.sh` zeigt beide. Zweite Instanz (`compose.instanz2.yaml`): nginx antwortet auf `127.0.0.1:8444` neben einer Instanz auf 443. Playbook-Erweiterung `gb_scanner2`: Syntax geprüft (ansible-core 2.14), `gb_compose` für true/false/ohne `-e` gerendert, die Anmelde-Logik zweimal hintereinander gegen gvmd ausgeführt (`Scanner created`, dann `schon angemeldet`). **Nicht** getestet: das Playbook selbst gegen eine VM und der zweite Scanner unter rootless Podman
