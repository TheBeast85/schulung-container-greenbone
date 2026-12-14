# Tag 0 – Vorbereitung der Laborumgebung (Trainer)

> Dieser Teil wird **vor** der Schulung vom Trainer erledigt. Die Installation von RHEL 9 selbst macht der TN an Tag 1 auf VM1 – VM2 kann der Trainer vorinstallieren oder der TN installiert sie am Ende von Tag 4 / Anfang Tag 5 (gute Wiederholung).

## 1. Hardware / Virtualisierung

| VM | Name | vCPU | RAM | Disk | Zweck |
|---|---|---|---|---|---|
| VM1 | `lab-docker` | 4 | 8 GB (besser 12) | 80 GB | Tag 1–4: Linux, Docker, k3s, Greenbone unter Docker, **Scan-Ziel**; Tag 6: **Ansible-Steuerknoten** für VM2 |
| VM2 | `lab-podman` | 4 | 8 GB (besser 12) | 80 GB | Tag 5–7: Podman, Greenbone CE auf Podman |

Greenbone Community Edition braucht **mindestens 2 CPU / 4 GB RAM / 20 GB**, empfohlen **4 CPU / 8 GB / 60 GB**. Mit weniger RAM bricht das Laden des Feeds oder ein Scan ab (OOM).

> **Wichtig für VM2 – Partitionierung:** Greenbone läuft ab Tag 6 **rootless**. Images, Feed und Datenbank liegen dann im Home-Verzeichnis unter `~/.local/share/containers`, im Test rund **35 GB**, mit Updates und Berichten schnell mehr. Die automatische Partitionierung von RHEL legt ein eigenes `/home` an und begrenzt `/` auf höchstens 70 GB. Wie viel `/home` bekommt, hängt von Plattengröße und Swap ab und reicht für Greenbone oft nicht. Bei der Installation von VM2 deshalb **„Custom“ partitionieren und kein eigenes `/home` anlegen** (alles in `/`) oder `/home` mindestens 60 GB geben. Kontrolle nach der Installation: `df -h /home`.

Hypervisor: beliebig (VMware Workstation/ESXi, Hyper-V, VirtualBox, Proxmox, KVM).

## 2. Netzwerk

Jede VM bekommt **zwei Netzwerkkarten**:

1. **NAT** (Internetzugang für Pakete, Images, Feed) – Adresse per DHCP
2. **Host-Only / internes Labornetz** `192.168.56.0/24` – statisch:
   - VM1 `lab-docker`: `192.168.56.10`
   - VM2 `lab-podman`: `192.168.56.20`
   - Arbeitsplatz des TN (Host-Adapter): `192.168.56.1`

> Hinweis für den Trainer: Diese zwei Netzwerkkarten sind didaktisch gewollt. Der TN lernt an Tag 1, welche Route wohin führt (`ip route`), und an Tag 4 den Unterschied zwischen „NAT des Hypervisors“ und „NAT von Docker“.

Falls nur ein Netz möglich ist (z. B. Bridged ins Firmen-WLAN): **Unbedingt ein isoliertes Netz verwenden**, weil das Ziel absichtlich verwundbar ist.

## 3. Installationsmedium und Subscription

1. Red-Hat-Developer-Konto anlegen: https://developers.redhat.com → „Join“ (kostenlos, „Red Hat Developer Subscription for Individuals“).
2. ISO herunterladen: „Red Hat Enterprise Linux 9.x Binary DVD“ (x86_64).
3. Zugangsdaten für `subscription-manager register` bereithalten (der TN registriert an Tag 1 selbst).

Alternative ohne Subscription: **Rocky Linux 9** oder **AlmaLinux 9** – alle Befehle der Schulung funktionieren identisch, nur `subscription-manager` entfällt und EPEL wird mit `dnf install epel-release` aktiviert.

## 4. Snapshots

Snapshot-Plan (vom TN am Ende jedes Tages):

| Snapshot | Zeitpunkt |
|---|---|
| `t1-basis` | VM1 nach Tag 1 (installiert, aktualisiert, SSH, Benutzer) |
| `t2-docker` | VM1 nach Tag 2 |
| `t3-k8s` | VM1 nach Tag 3 (k3s wieder deinstalliert) |
| `t4-greenbone-docker` | VM1 nach Tag 4 (Ziel-Container laufen weiter!) |
| `t5-podman` | VM2 nach Tag 5 |
| `t6-greenbone-podman` | VM2 nach Tag 6 (Feed geladen) – **wichtig**, spart Stunden |

## 5. Ein-VM-Variante (falls nur ein System verfügbar)

- Tag 1–4 wie beschrieben auf VM1.
- Zu Beginn von Tag 5: Greenbone-Docker-Stack und Docker vollständig entfernen:
  ```bash
  cd ~/greenbone-docker && docker compose -p greenbone-community-edition down -v
  sudo systemctl disable --now docker.socket docker.service
  sudo dnf remove -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  sudo rm -rf /var/lib/docker /var/lib/containerd
  ```
- Ziel-Container an Tag 5 mit **Podman** neu bauen (gute Übung!) und auf Port 8080/6379 veröffentlichen.
- Scan-Ziel ist dann die **eigene IP** der VM (nicht `127.0.0.1` – siehe Tag 4, Abschnitt „localhost im Container“).

## 6. Checkliste vor Schulungsbeginn

- [ ] ISO und Subscription-Zugang vorhanden
- [ ] VM1 angelegt (leer, ISO eingelegt), VM2 angelegt
- [ ] Host-Only-Netz 192.168.56.0/24 vorhanden, Host hat 192.168.56.1
- [ ] Internetzugang der VMs geprüft (Proxy? Dann Proxy-Konfiguration für dnf **und** Docker/Podman vorbereiten)
- [ ] VM1 erreicht VM2 per SSH (Port 22 im Labornetz), `ansible-core` ist aus den Standard-Paketquellen installierbar (Tag 6)
- [ ] Am Arbeitsplatz dürfen TN eine Route setzen (Windows: Administrator-PowerShell, Tag 4, Hands-on 3f)
- [ ] Zugriff auf `registry.community.greenbone.net`, `docker.io`, `quay.io`, `download.docker.com`, `get.k3s.io` nicht durch Firmen-Proxy/Firewall blockiert
- [ ] Ordner `material/` dieser Schulung auf einem USB-Stick oder per Git/SCP bereitstellbar
