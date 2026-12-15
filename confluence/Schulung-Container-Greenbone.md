> **Hinweis zum Dokument:** Diese Seite wird automatisch aus dem Git-Repository erzeugt: https://github.com/TheBeast85/schulung-container-greenbone – Änderungen bitte dort vornehmen und die Datei `confluence/Schulung-Container-Greenbone.md` neu importieren. Alle Dateien aus dem Ordner `material/` liegen im Repository und stehen zusätzlich im Anhang.

**Inhalt**

1. Überblick
2. Tag 0 – Vorbereitung der Laborumgebung (Trainer)
3. Tag 1 – Linux-Grundlagen auf Red Hat Enterprise Linux 9
4. Tag 2 – Docker-Grundlagen
5. Tag 3 – Kubernetes-Grundlagen (Hands-on mit k3s)
6. Tag 4 – Container-Netzwerk & NAT, Scan-Ziel und Greenbone (OpenVAS) unter Docker
7. Tag 5 – Podman: Docker-Wissen übertragen und erweitern
8. Tag 6 – Greenbone Community Edition auf Podman
9. Tag 7 – Schwachstellenscan, Auswertung, Behebung, Betrieb und Abschluss
10. Spickzettel – Linux · Docker · Podman · Kubernetes · Greenbone
11. Eselsbrücken – Befehle, die hängen bleiben
12. Lösungen (für den Trainer)
13. Anhang: Begleitmaterial

# Überblick

**Dauer:** 7 Tage à ca. 7 Stunden (09:00–16:30, Mittag 12:00–13:00, je zwei kurze Pausen)
**Format:** 1 Teilnehmer (TN) ca. 25 % Theorie / 75 % Hands-on
**Zielgruppe:** technisch versiert, wenig Linux-Erfahrung, keine Vorkenntnisse zu Containern

---

## 1. Gesamtziel

Am Ende von Tag 7 hat der TN **selbstständig**

1. auf Red Hat Enterprise Linux 9 eine Podman-Umgebung aufgebaut,
2. darin die **Greenbone Community Edition** (OpenVAS) als Container-Stack betrieben,
3. ein **absichtlich verwundbares Testziel** in einem zweiten System im Netzwerk bereitgestellt,
4. einen **Schwachstellenscan** auf dieses Ziel gestartet, den Bericht gelesen, einen Befund nachvollzogen, behoben und durch einen zweiten Scan bestätigt.

Dazu kann er sicher mit Containern umgehen: Container starten/stoppen, **eine Shell im Container öffnen** (`docker exec -it … bash`), Logs lesen, Netzwerke und Ports verstehen (inkl. NAT) und **den Überblick über viele Container behalten**.

## 2. Aufbau in 5 Schritten

| Schritt | Tage | Thema | Ergebnis |
|---|---|---|---|
| **1** | Tag 1–3 | Grundlagen Linux, Docker, Kubernetes – Hands-on auf eigenem RHEL 9 | eigene Laborumgebung, sicherer Umgang mit Shell, Docker und `kubectl` |
| **2** | Tag 4 | Greenbone (OpenVAS) als Docker-Stack + eigener Ziel-Container, **Netzwerk & NAT** | laufender Scanner unter Docker, Ziel-Container, NAT verstanden |
| **3** | Tag 5 | Podman: rootless/rootful, Pods, Kubernetes-YAML, systemd/Quadlet | zweites System mit Podman, Docker-Wissen übertragen |
| **4** | Tag 6 | Greenbone Community Edition auf Podman, Einrichtung als **Ansible-Playbook** | betriebsbereiter Scanner auf Podman, reproduzierbar aus einer Datei, Feed aktuell |
| **5** | Tag 7 | Scan, Auswertung, Behebung, Re-Scan, Betrieb, Abschlussprüfung | **Ziel der Schulung erreicht** |

## 3. Tagesübersicht

| Tag | Datei | Inhalte (Kurz) |
|---|---|---|
| 0 | „Tag 0 – Vorbereitung der Laborumgebung (Trainer)“ | Vorbereitung durch den Trainer: VMs, Netzwerk, Subscriptions |
| 1 | „Tag 1 – Linux-Grundlagen auf Red Hat Enterprise Linux 9“ | RHEL 9 installieren, SSH, Shell, Dateien, Rechte, Pakete, Dienste, Netzwerk, Firewall, SELinux |
| 2 | „Tag 2 – Docker-Grundlagen“ | Container-Konzept, Docker installieren, Images, Container, **bash im Container**, Volumes, Dockerfile, Compose, **Skalieren**, **Überblick behalten** |
| 3 | „Tag 3 – Kubernetes-Grundlagen (Hands-on mit k3s)“ | Kubernetes-Konzepte, k3s, Pods/Deployments/Services, `kubectl exec`, Skalieren, Self-Healing, Namespaces |
| 4 | „Tag 4 – Container-Netzwerk & NAT, Scan-Ziel und Greenbone (OpenVAS) unter Docker“ | **Docker-Netzwerk, NAT, Port-Publishing, Firewall**, isoliert testen, Route statt NAT, Ziel-Container bauen, Greenbone-Stack unter Docker |
| 5 | „Tag 5 – Podman: Docker-Wissen übertragen und erweitern“ | Podman installieren, rootless vs. rootful, Pods, `podman kube`, Quadlet, Cockpit |
| 6 | „Tag 6 – Greenbone Community Edition auf Podman“ | **Ansible** (Playbook von VM1 aus), Greenbone CE auf Podman **rootless** (ohne sudo), Feed, Zugriff per SSH-Tunnel, Autostart als Benutzerdienst |
| 7 | „Tag 7 – Schwachstellenscan, Auswertung, Behebung, Betrieb und Abschluss“ | Ziel/Aufgabe anlegen, Scan, Bericht, Befund nachweisen, Patch, Re-Scan, Betrieb, **Greenbone skalieren (zweiter OpenVAS-Scanner, zweite Instanz)**, Prüfung |

Begleitmaterial:

- „Spickzettel – Linux · Docker · Podman · Kubernetes · Greenbone“ – Docker ↔ Podman ↔ kubectl, Linux-Grundbefehle, Skalieren, „Überblick behalten“, Tastenkürzel
- `handout/spickzettel.pdf` – **zum Ausdrucken für die TN**: zwei A4-Seiten mit Tastenkürzeln (deutsche Tastatur: Sonderzeichen, Kopieren/Einfügen je Terminal, bash, Tabs, tmux, Container-Shells) und den wichtigsten Befehlen (Quelle: `handout/spickzettel.html`)
- „Eselsbrücken – Befehle, die hängen bleiben“ – Merksprüche zu den wichtigsten Befehlen, nach Tagen geordnet
- „Lösungen (für den Trainer)“ – Lösungen zu Kontrollfragen und Übungen (nur für den Trainer)
- [material/](https://github.com/TheBeast85/schulung-container-greenbone/tree/main/material) – Dockerfiles, Compose-Dateien, Kubernetes-Manifeste, Hilfsskripte

## 4. Laborarchitektur

```text
                 Labornetz 192.168.56.0/24 (Host-Only / internes Netz, KEIN Produktivnetz)
   ┌────────────────────────────────────────┐         ┌────────────────────────────────────────┐
   │ VM1  lab-docker   192.168.56.10        │         │ VM2  lab-podman   192.168.56.20        │
   │ RHEL 9 · Docker CE · (Tag 3: k3s)      │         │ RHEL 9 · Podman (rootless) · Cockpit   │
   │                                        │         │                                        │
   │  docker0 172.17.0.0/16                 │         │  Netz "greenbone-community-edition_default" │
   │  zielnetz 172.30.0.0/24                │         │   ├─ gvmd, pg-gvm, redis, ospd-openvas │
   │   ├─ ziel-web  (httpd 2.4.49) :8080 ◄──┼── Scan ─┼───┤  openvasd, gsad, nginx ...         │
   │   └─ ziel-redis (redis 5)     :6379 ◄──┼─────────┼───┘                                    │
   │  Tag 4: Greenbone-Stack unter Docker   │         │  nginx 127.0.0.1:443   ◄── SSH-Tunnel  │
   └────────────────────────────────────────┘         └────────────────────────────────────────┘
                     ▲                                                  ▲
                     └──────────── SSH vom Arbeitsplatz des TN ─────────┘
```

**Warum zwei VMs?**

- Docker CE und Podman sollen auf RHEL nicht parallel installiert werden (Docker verlangt das Entfernen von `podman` und `runc`).
- Ein Scan „über das Netzwerk“ von VM2 auf VM1 ist realistischer als ein Scan auf denselben Host, und der TN sieht NAT/Port-Publishing von außen.
- Variante mit nur einer VM: siehe „Tag 0 – Vorbereitung der Laborumgebung (Trainer)“, Abschnitt „Ein-VM-Variante“.

## 5. Lernziele (überprüfbar)

Der TN kann nach der Schulung …

**Linux**
- sich per SSH anmelden, im Dateisystem navigieren, Dateien anlegen/bearbeiten (nano, vim-Grundlagen), Rechte lesen und setzen, mit `sudo` arbeiten
- Pakete mit `dnf` installieren, Dienste mit `systemctl` steuern, Logs mit `journalctl` lesen
- IP-Adressen, Routen, offene Ports und Firewall-Regeln anzeigen (`ip`, `ss`, `firewall-cmd`) und SELinux-Grundbegriffe erklären

**Container allgemein (Docker/Podman)**
- Image, Container, Registry, Layer, Volume, Netzwerk erklären und voneinander abgrenzen
- Container starten, stoppen, löschen, neu erzeugen; Logs lesen; **eine Shell im laufenden Container öffnen** und weiß, was zu tun ist, wenn es kein `bash` gibt
- eigene Images mit einem Dockerfile bauen, Daten in Volumes persistieren
- Multi-Container-Anwendungen mit Compose betreiben
- einen Dienst **skalieren** (`--scale`, `replicas`), die Last verteilen und begründen, warum zustandsbehaftete Dienste wie Datenbank oder Scanner eigene Daten je Instanz brauchen
- **den Überblick behalten**: Namenskonventionen, Labels, Compose-Projekte, `ps --format`, Filter, `stats`, `system df`, Cockpit
- Netzwerkmodi (bridge, host, none, eigene Netze) und **NAT (MASQUERADE/DNAT) bei veröffentlichten Ports** erklären und mit `nft`/`iptables` nachweisen
- einen Dienst in einem isolierten Container-Netz prüfen und ein Container-Netz per **Route** vom Arbeitsplatz erreichen (routed-Modus statt NAT)

**Kubernetes**
- Pod, Deployment, Service, Namespace erklären; Manifeste anwenden; Pods skalieren; mit `kubectl exec -it` in einen Pod gehen

**Podman**
- Unterschiede zu Docker (daemonlos, rootless, Pods, systemd) erklären, rootless vs. rootful begründet wählen und Greenbone rootless betreiben
- Container per Quadlet/systemd automatisch starten

**Ansible**
- erklären, wofür Ansible da ist (Soll-Zustand als Code, agentenlos über SSH, idempotent), ein Playbook lesen, mit `--check --diff` prüfen und ausführen
- Eigenschaften eines Container-Stacks als Variablen im Playbook ändern statt von Hand auf dem Server

**Greenbone**
- den Greenbone-Community-Stack aufsetzen, den Feed-Status prüfen, Admin-Passwort setzen
- Ziel, Portliste und Aufgabe anlegen, Scan starten und überwachen, Bericht interpretieren (Severity, QoD, CVE), Behebung per Re-Scan nachweisen
- **mehrere OpenVAS-Scanner** an einem gvmd betreiben (eigener redis und Socket je Scanner, per Playbook-Variable) und eine zweite, getrennte Greenbone-Instanz über den Projektnamen planen

## 6. Wichtige Sicherheitsregeln (am Tag 1 besprechen!)

1. **Scannen nur im Labornetz** und nur Systeme, für die eine Erlaubnis besteht. Ein Schwachstellenscan auf fremde Systeme kann strafbar sein (§ 202a ff. StGB) und Störungen verursachen.
2. Das Ziel enthält **absichtlich verwundbare Software**. Ports niemals ins Internet oder ins Firmennetz freigeben.
3. Labor-Passwörter sind Labor-Passwörter – nirgendwo sonst verwenden.
4. Snapshots der VMs am Ende jedes Tages (Rückfallpunkt bei Fehlern).

## 7. Methodik und Hinweise für den Trainer

- **Jeder Tag beginnt mit 15 min Wiederholung** (der TN erklärt dem Trainer den Vortag – nicht umgekehrt) und endet mit Kontrollfragen + Tageslog.
- **Tageslog:** Der TN führt eine Datei `~/tageslog.md`, in der er jeden neuen Befehl mit einem Satz in eigenen Worten notiert. Das ist am Ende sein persönliches Nachschlagewerk.
- **Jeder Befehl in den Unterlagen hat einen Kommentar** (`# …`), der sagt, was er tut; eigene Zeilen `#   …` zeigen die erwartete Ausgabe. Die Lesehilfe dazu steht in Tag 1, Hands-on 3, und auf dem Spickzettel.
- **Vor jedem Hands-on steht ein Kasten „Wozu? / Was passiert? / Erfolg erkennst du an“.** Ihn zuerst gemeinsam lesen: Der TN soll wissen, wofür er gleich tippt und woran er merkt, dass es geklappt hat. Am Ende des Hands-on die Erfolgszeile vom TN selbst prüfen lassen.
- „Erst kaputt machen, dann reparieren“: Viele Übungen enthalten absichtlich Fehler (falscher Port, fehlendes Netz, SELinux-Label). Fehlermeldungen lesen ist ein Lernziel.
- **Lange Wartezeiten einplanen:** Der Greenbone-Feed lädt beim ersten Start 20 Minuten bis mehrere Stunden (je nach Leitung/CPU). Deshalb wird der Stack an Tag 4 und Tag 6 **morgens** gestartet; die Wartezeit wird mit Theorie und Übungen gefüllt.
- Die Theorieblöcke sind bewusst kurz. Wenn der TN schneller ist, gibt es pro Tag „Bonus“-Aufgaben.

## 8. Benötigtes Material

- 2 VMs gemäß „Tag 0 – Vorbereitung der Laborumgebung (Trainer)“ (oder physische Rechner)
- Internetzugang aus den VMs (Paketquellen, Container-Registries, Greenbone-Feed)
- kostenlose **Red Hat Developer Subscription** (bis zu 16 Systeme) oder alternativ Rocky Linux 9 / AlmaLinux 9 (befehlskompatibel)
- Arbeitsplatz des TN mit SSH-Client (Windows Terminal / PowerShell `ssh`, PuTTY oder MobaXterm) und Browser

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

- ☐ ISO und Subscription-Zugang vorhanden
- ☐ VM1 angelegt (leer, ISO eingelegt), VM2 angelegt
- ☐ Host-Only-Netz 192.168.56.0/24 vorhanden, Host hat 192.168.56.1
- ☐ Internetzugang der VMs geprüft (Proxy? Dann Proxy-Konfiguration für dnf **und** Docker/Podman vorbereiten)
- ☐ VM1 erreicht VM2 per SSH (Port 22 im Labornetz), `ansible-core` ist aus den Standard-Paketquellen installierbar (Tag 6)
- ☐ Am Arbeitsplatz dürfen TN eine Route setzen (Windows: Administrator-PowerShell, Tag 4, Hands-on 3f)
- ☐ Zugriff auf `registry.community.greenbone.net`, `docker.io`, `quay.io`, `download.docker.com`, `get.k3s.io` nicht durch Firmen-Proxy/Firewall blockiert
- ☐ Ordner `material/` dieser Schulung auf einem USB-Stick oder per Git/SCP bereitstellbar

# Tag 1 – Linux-Grundlagen auf Red Hat Enterprise Linux 9

**Schritt 1 (Teil 1/3)** · System: VM1 `lab-docker`

## Lernziele

- RHEL 9 installieren, registrieren, aktualisieren
- per SSH arbeiten, sich im Dateisystem orientieren, Dateien bearbeiten
- Benutzer, Gruppen, Rechte und `sudo` verstehen
- Pakete (`dnf`), Dienste (`systemctl`) und Logs (`journalctl`) beherrschen
- Netzwerk, offene Ports, Firewall und SELinux anzeigen – das Fundament für alles Container-Netzwerk ab Tag 2

## Zeitplan

| Zeit | Block |
|---|---|
| 09:00 | Begrüßung, Ziele, Sicherheitsregeln (README Abschnitt 6), Laborarchitektur |
| 09:30 | **Hands-on 1:** RHEL 9 installieren |
| 10:30 | **Hands-on 2:** Registrieren, aktualisieren, SSH vom Arbeitsplatz |
| 11:00 | Theorie + Hands-on 3: Shell, Dateisystem, Navigation, Hilfe |
| 12:00 | Mittag |
| 13:00 | Hands-on 4: Dateien bearbeiten, Pipes, Suchen |
| 13:45 | Hands-on 5: Benutzer, Gruppen, Rechte, sudo |
| 14:30 | Hands-on 6: Pakete, Dienste, Logs, Prozesse |
| 15:15 | Hands-on 7: Netzwerk, Ports, Firewall, SELinux |
| 16:00 | Kontrollfragen, Tageslog, Snapshot `t1-basis` |

---

## Hands-on 1 – Installation RHEL 9 (VM1)

> **Wozu?** Ohne eigenes System kein Labor. Wer einmal selbst installiert hat, weiß später, woher Hostname, Netzwerkkarten und Benutzer kommen.
> **Was passiert?** Im Installer werden Software-Auswahl (ohne GUI), Platte, zwei Netzwerkkarten (NAT fürs Internet, Host-Only fürs Labor), root-Passwort und der Benutzer `schulung` mit sudo-Recht festgelegt.
> **Erfolg erkennst du an:** Die VM startet neu und zeigt eine Anmeldeaufforderung; `schulung` kann sich anmelden.

Im Installer (Anaconda):

1. Sprache: Deutsch oder Englisch (Empfehlung: **Englisch** – Fehlermeldungen lassen sich besser googeln), Tastatur: Deutsch.
2. **Software Selection:** „Server“ (ohne GUI) – *nicht* „Server with GUI“.
3. **Installation Destination:** automatische Partitionierung.
4. **Network & Host Name:**
   - Hostname `lab-docker`
   - Netzwerkkarte 1 (NAT): DHCP, „Connect automatically“ an
   - Netzwerkkarte 2 (Host-Only): IPv4 manuell `192.168.56.10/24`, **kein Gateway**, „Connect automatically“ an
5. **Root Password:** setzen, „Allow root SSH login with password“ **aus**.
6. **User Creation:** Benutzer `schulung`, „Make this user administrator“ **an** (→ Mitglied der Gruppe `wheel`, darf `sudo`).
7. Installation starten, neu starten.

> **Theorie (5 min):** Warum kein GUI? Server werden fast immer per SSH administriert. Container-Hosts haben in der Regel keine grafische Oberfläche. Die Web-Oberfläche **Cockpit** (Tag 5) ersetzt einiges davon.

## Hands-on 2 – Registrieren, Updates, SSH

> **Wozu?** Ab jetzt arbeiten wir nicht mehr an der VM-Konsole, sondern bequem und sicher per SSH vom Arbeitsplatz, so wie mit jedem Server in der Praxis.
> **Was passiert?** Die VM wird bei Red Hat registriert (Paketquellen), auf den neuesten Stand gebracht und neu gestartet. Dann meldest du dich vom Arbeitsplatz per SSH an und bestätigst den Host-Key; im Bonus ersetzt ein Schlüssel das Passwort.
> **Erfolg erkennst du an:** `ssh schulung@192.168.56.10` öffnet eine Shell auf `lab-docker`; mit Schlüssel ohne Passwortabfrage.

An der VM-Konsole anmelden als `schulung`:

```bash
sudo subscription-manager register --username <RH-Benutzer>   # fragt nach dem Passwort
sudo subscription-manager status                              # ist das System bei Red Hat registriert? (nur RHEL)
sudo dnf -y update                                            # alle Pakete auf den neuesten Stand bringen (-y: ohne Rückfrage)
sudo reboot                                                   # neu starten, damit ein neuer Kernel aktiv wird
```

Vom **Arbeitsplatz** (Windows: PowerShell/Windows Terminal):

```powershell
ssh schulung@192.168.56.10                      # Anmeldung als schulung auf VM1 (fragt beim ersten Mal nach dem Fingerabdruck)
```

Beim ersten Mal erscheint der **Host-Key-Fingerprint** → erklären, was das ist (Schutz vor Man-in-the-Middle), mit `yes` bestätigen.

**Bonus:** SSH-Schlüssel statt Passwort:

```powershell
ssh-keygen -t ed25519            # auf dem Arbeitsplatz, Enter für Standardpfad
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh schulung@192.168.56.10 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"  # öffentlichen Schlüssel an VM1 anhängen (Windows-Ersatz für ssh-copy-id)
```

> **Und Post-Quanten-Sicherheit?** Einen post-quantensicheren **Schlüsseltyp** gibt es in OpenSSH (Stand Dez. 2026) nicht. `ssh -Q key` listet nur ed25519, ECDSA und RSA, deshalb bleibt `ed25519` die richtige Wahl. Bei SSH sitzt der Quantenschutz an anderer Stelle, im **Schlüsselaustausch** (Key Exchange). Dort wird der Sitzungsschlüssel ausgehandelt, der den gesamten Verkehr verschlüsselt. Ist der Austausch nur klassisch, könnte jemand die Sitzung heute mitschneiden und später mit einem Quantencomputer entschlüsseln („harvest now, decrypt later“). Der hybride Austausch **`mlkem768x25519-sha256`** (ML-KEM nach FIPS 203 plus X25519) verhindert das. Der `ed25519`-Schlüssel dient nur der Anmeldung im Moment des Verbindungsaufbaus; ein künftiger Quantencomputer kann eine vergangene Anmeldung nicht nachträglich fälschen.
>
> RHEL 9 bringt den hybriden Austausch mit, die Standard-Kryptorichtlinie schaltet ihn aber nicht ein. Auf der VM einschalten:
>
> ```bash
> ssh -Q kex | grep mlkem                              # mlkem768x25519-sha256 – wird unterstützt
> sudo update-crypto-policies --set DEFAULT:PQ         # Richtlinie DEFAULT plus Post-Quanten-Verfahren
> sudo systemctl restart sshd                          # sshd neu starten, damit er die neue Richtlinie liest
> update-crypto-policies --show                        # DEFAULT:PQ
> ```
>
> Kontrolle vom Arbeitsplatz aus:
>
> ```powershell
> ssh -V                                               # OpenSSH ab 9.9 kann mlkem768x25519
> ssh -v schulung@192.168.56.10 exit 2>&1 | findstr "kex: algorithm"  # -v: Verbindung ausführlich protokollieren, findstr filtert das Schlüsselaustausch-Verfahren heraus
> #   debug1: kex: algorithm: mlkem768x25519-sha256    ← quantensicherer Schlüsselaustausch
> #   debug1: kex: algorithm: curve25519-sha256        ← klassisch: Client zu alt oder Richtlinie nicht aktiv
> ```
>
> Warum das wichtig ist und wie man Post-Quanten-Verfahren in Produktivumgebungen einführt, behandelt Tag 6 ausführlich (Theorie „Warum Post-Quanten-Kryptografie?“). Dort wird auch die Greenbone-Oberfläche auf TLS 1.3 mit Post-Quanten-Schlüsselaustausch festgelegt.
>
> Ist der Client älter, fällt die Verbindung ohne Fehlermeldung auf den klassischen Austausch zurück. Darum mit `-v` nachprüfen statt annehmen. Getestet auf Rocky Linux 9.9 (OpenSSH 9.9): mit `DEFAULT` wird `curve25519-sha256` ausgehandelt, mit `DEFAULT:PQ` `mlkem768x25519-sha256`.

## Hands-on 3 – Shell, Dateisystem, Hilfe

> **Wozu?** Alles Weitere, auch Docker, Podman und Greenbone, bedienst du in der Shell. Wer sich im Dateibaum auskennt und Hilfe selbst findet, ist unabhängig.
> **Was passiert?** Wir lernen den Aufbau eines Befehls, die wichtigsten Verzeichnisse (wo später Container-Daten und Sockets liegen) und die Hilfesysteme `--help`, `man`, Tab-Vervollständigung.
> **Erfolg erkennst du an:** Du findest dich mit `cd`, `ls`, `pwd` zurecht und kannst zu einem unbekannten Befehl selbst die Option nachschlagen.

### Theorie (20 min)

- **Shell** = Kommandozeileninterpreter (hier: `bash`). Aufbau eines Befehls: `befehl -optionen argumente`
- **Alles ist eine Datei**, es gibt keine Laufwerksbuchstaben, nur einen Baum ab `/`.

| Pfad | Inhalt | Relevanz in dieser Schulung |
|---|---|---|
| `/etc` | Konfiguration | `/etc/containers/`, `/etc/docker/`, `/etc/hosts` |
| `/var` | veränderliche Daten | `/var/lib/docker`, `/var/lib/containers`, `/var/log` |
| `/home/<user>` | Benutzerverzeichnis (`~`) | Compose-Dateien, rootless Podman-Daten |
| `/usr/bin`, `/usr/sbin` | Programme | `docker`, `podman`, `kubectl` |
| `/proc`, `/sys` | virtuelle Kernel-Infos | Namespaces, cgroups (Tag 2) |
| `/run` | Laufzeitdaten (Sockets, PIDs) | `/run/docker.sock`, `/run/podman/podman.sock` |
| `/tmp` | temporär | |

- Absolute (`/etc/hosts`) vs. relative Pfade (`../datei`), `.` = hier, `..` = eine Ebene höher, `~` = Home
- **Tab-Vervollständigung** und **Pfeil hoch** (History), `Strg+R` (History durchsuchen), `Strg+C` (abbrechen), `Strg+L` (Bildschirm leeren)

**So liest du die Befehle in diesen Unterlagen** (gilt für alle Tage, steht auch im Spickzettel):

| Zeichen | Bedeutung | Beispiel |
|---|---|---|
| `# …` | Kommentar: erklärt den Befehl, die Shell ignoriert alles ab `#` | `df -h   # freier Platz` |
| `#   …` in einer eigenen Zeile | so sieht die **Ausgabe** aus, nicht abtippen | `#   active (running)` |
| `<…>` | Platzhalter, durch den eigenen Wert ersetzen (ohne `< >`) | `docker logs <container>` |
| `\` am Zeilenende | der Befehl geht in der nächsten Zeile weiter | lange `docker run`-Befehle |
| `\|` (Pipe) | Ausgabe des linken Befehls wird Eingabe des rechten | `ps aux \| grep sshd` |
| `>` / `>>` | Ausgabe in Datei schreiben (überschreiben / anhängen) | `echo hallo > datei` |
| `2>/dev/null` | Fehlermeldungen wegwerfen | `ls /gibtsnicht 2>/dev/null` |
| `;` | Befehle nacheinander, egal ob erfolgreich | `docker stop x ; docker rm x` |
| `&&` / `\|\|` | nächster Befehl nur bei Erfolg / nur bei Fehler | `mkdir a && cd a` |
| `$(…)` | Ausgabe eines Befehls an dieser Stelle einsetzen | `docker exec $(docker ps -q) …` |
| `$NAME` | Inhalt einer Variable | `echo $HOME` |
| eingerückte Zeilen nach `exec -it … bash` | werden **im Container** getippt, `exit` führt zurück | Tag 2, Hands-on 3 |
| `sudo` vorne | als root ausführen (fragt das eigene Passwort) | `sudo dnf install …` |

### Übung

```bash
pwd                      # wo bin ich?
ls                       # was liegt hier?
ls -la                   # alles, auch versteckte Dateien, mit Details
cd /etc ; ls ; cd ~      # wechseln und zurück
ls -l /etc/os-release    # Rechte, Besitzer und Größe einer Datei anzeigen
cat /etc/os-release      # Distribution und Version
uname -r                 # Kernel-Version
hostnamectl              # Rechnername, Betriebssystem, Kernel und Virtualisierung auf einen Blick
man ls                   # Handbuch (q = beenden, /wort = suchen)
ls --help | less         # Kurzhilfe seitenweise
```

**Aufgabe 3.1:** Finde heraus, wie groß das Wurzeldateisystem ist und wie viel frei ist (`df -h`). Wie viel RAM hat die VM (`free -h`)? Wie viele CPUs (`nproc`)? → Notieren, Greenbone braucht später 4 CPUs / 8 GB.

## Hands-on 4 – Dateien bearbeiten, Pipes, Suchen

> **Wozu?** Konfigurationsdateien ändern, lange Ausgaben filtern und Dinge im System finden – das braucht man jeden Tag, später z. B. um in Logs von 25 Containern die eine Fehlerzeile zu finden.
> **Was passiert?** Dateien anlegen, umlenken (`>`, `>>`), mit nano und vim bearbeiten, Befehle mit `|` verketten und mit `grep`, `find`, `less` suchen.
> **Erfolg erkennst du an:** Du kannst eine Datei mit vim ändern und speichern und eine Ausgabe mit `| grep` auf die interessante Zeile eingrenzen.

```bash
mkdir -p ~/uebung/tag1 && cd ~/uebung/tag1  # -p: auch fehlende Elternordner anlegen; && = nur bei Erfolg hineinwechseln
touch leer.txt                            # leere Datei anlegen (bzw. Zeitstempel aktualisieren)
echo "Hallo Container" > gruss.txt        # > überschreibt
echo "Zweite Zeile"   >> gruss.txt        # >> hängt an
cat gruss.txt                             # Inhalt ausgeben
cp gruss.txt kopie.txt ; mv kopie.txt umbenannt.txt ; rm umbenannt.txt  # kopieren, umbenennen, löschen (ohne Papierkorb!); ; trennt Befehle
nano notizen.txt                          # Strg+O speichern, Strg+X beenden
```

**vim-Minimum** (steht auf jedem Server zur Verfügung, deshalb muss man es *bedienen* können):

| Taste | Wirkung |
|---|---|
| `i` | Einfügemodus |
| `Esc` | zurück in Befehlsmodus |
| `:w` / `:q` / `:wq` / `:q!` | speichern / beenden / beides / verwerfen |
| `/text` | suchen |
| `dd` / `u` | Zeile löschen / rückgängig |

**Pipes und Filter** – das wichtigste Konzept für den späteren Umgang mit Container-Ausgaben:

```bash
cat /etc/passwd | wc -l                   # wie viele Benutzer?
grep schulung /etc/passwd                 # Zeile mit 'schulung'
grep -i "error" /var/log/messages 2>/dev/null | tail -5   # Fehlerkanal unterdrücken
ls -l /etc | sort -k5 -n | tail -3        # die drei größten Dateien in /etc
find /etc -name "*.conf" | head           # alle .conf-Dateien unter /etc suchen, head zeigt nur die ersten 10
sudo tail -f /var/log/messages            # live mitlesen, Strg+C beendet
```

- `stdin` (0), `stdout` (1), `stderr` (2); `2>&1` leitet Fehler in die normale Ausgabe
- `less` (blättern), `head`/`tail`, `grep`, `wc`, `sort`, `uniq`, `cut`, `awk '{print $1}'`

**Aufgabe 4.1:** Gib alle Zeilen aus `/etc/services` aus, die den Port `9392` oder `443/tcp` enthalten. (Lösung in „Lösungen (für den Trainer)“.)

## Hands-on 5 – Benutzer, Gruppen, Rechte, sudo

> **Wozu?** Rechte entscheiden, wer was darf – auf dem Host und im Container. Tag 6 baut darauf auf (rootless Podman, Volume-Rechte, UID 1001 im Container).
> **Was passiert?** Wir lesen `ls -l` Spalte für Spalte, legen einen Testbenutzer an, ändern Rechte mit `chmod`/`chown` und sehen, wie `sudo` über die Gruppe `wheel` freigeschaltet wird.
> **Erfolg erkennst du an:** Du kannst begründen, warum ein Benutzer eine Datei lesen darf oder nicht, und `id` zeigt die erwarteten Gruppen.

### Theorie

```text
-rwxr-x---.  1 schulung wheel  120  2. Dez 10:00 skript.sh
│└┬┘└┬┘└┬┘│     │        │
│ │  │  │ └ SELinux-Kontext vorhanden (Punkt)
│ │  │  └ andere (others)
│ │  └ Gruppe
│ └ Besitzer
└ Typ: - Datei, d Verzeichnis, l Link, s Socket
```

r=4, w=2, x=1 → `chmod 750` = rwx r-x ---

### Übung

```bash
id                                         # meine UID, Gruppen
sudo useradd -m testuser ; sudo passwd testuser  # Benutzer mit Home-Verzeichnis (-m) anlegen, dann Passwort setzen
sudo groupadd labor ; sudo usermod -aG labor schulung  # Gruppe anlegen; -aG = zusätzlich (append) in die Gruppe aufnehmen, ohne -a fliegt man aus allen anderen
id schulung                                # neue Gruppe erst nach neuem Login aktiv!
cd ~/uebung/tag1                           # zurück in den Übungsordner
printf '#!/bin/bash\necho "Ich laufe als $(whoami)"\n' > skript.sh
./skript.sh                                # Permission denied – warum?
chmod +x skript.sh ; ./skript.sh           # Ausführrecht setzen und das Skript aus dem aktuellen Ordner (./) starten
sudo ./skript.sh                           # läuft als root
sudo -i ; whoami ; exit                    # root-Shell (sparsam verwenden!)
ls -l /run/ | grep sock                    # Sockets – an Tag 2 wichtig: docker.sock
```

> **Merke für Tag 2:** Wer zur Gruppe `docker` gehört, darf den Docker-Socket benutzen – und das ist **gleichbedeutend mit root-Rechten**. Das ist einer der Gründe für rootless Podman (Tag 5).

## Hands-on 6 – Pakete, Dienste, Logs, Prozesse

> **Wozu?** Docker, firewalld und sshd sind Pakete und Dienste. Wer installieren, starten und Logs lesen kann, kann später jeden Container-Dienst diagnostizieren.
> **Was passiert?** Pakete mit `dnf` suchen und installieren, Dienste mit `systemctl` steuern, mit `journalctl` Logs lesen und mit `ps`/`top` Prozesse ansehen.
> **Erfolg erkennst du an:** Ein Dienst lässt sich starten, stoppen und für den Bootvorgang ein- und ausschalten, und du findest seine Meldungen im Journal.

```bash
dnf repolist                               # aktive Paketquellen
dnf search tcpdump                         # Paketquellen nach einem Paket durchsuchen
sudo dnf -y install tcpdump bind-utils nmap-ncat vim tree bash-completion git jq  # Werkzeuge für die ganze Woche installieren
rpm -qa | grep -i podman                   # installierte Pakete filtern
dnf provides */ss                          # welches Paket liefert 'ss'?

systemctl status sshd                      # Zustand des SSH-Dienstes (läuft? seit wann? letzte Logzeilen)
sudo systemctl restart sshd                # Dienst neu starten (braucht root)
systemctl list-units --type=service --state=running  # alle laufenden Dienste auflisten
systemctl is-enabled firewalld             # startet der Dienst beim Booten? (enabled/disabled)
journalctl -u sshd --since "1 hour ago"    # Logs eines Dienstes (-u = Unit) der letzten Stunde
journalctl -f                              # live, wie tail -f
journalctl -p err -b                       # nur Fehler seit Boot

ps aux | head ; ps aux | grep sshd         # alle Prozesse (erste 10 Zeilen), dann nur die mit "sshd"
top                                        # q beendet; besser: sudo dnf install htop (EPEL)
kill <PID>                                 # Prozess beenden
```

> **Brücke zu Containern:** Ein Container ist aus Sicht des Hosts **nur ein Prozess** (bzw. eine Prozessgruppe). An Tag 2 sehen wir den nginx-Container in `ps aux` auf dem Host wieder.

**Aufgabe 6.1:** Installiere den Webserver `httpd`, starte ihn, aktiviere den Autostart, prüfe mit `curl http://localhost`, stoppe ihn wieder und entferne den Autostart. Welche Befehle hast du verwendet? (→ Tageslog)

## Hands-on 7 – Netzwerk, Ports, Firewall, SELinux

> **Wozu?** Das Fundament für Tag 4: Container-Netze sind nichts anderes als Linux-Netzwerk (Schnittstellen, Routen, Paketfilter). Wer hier `ip route` und `ss` versteht, versteht später NAT und Routing bei Docker.
> **Was passiert?** Wir lesen Schnittstellen, Routen und DNS der VM, sehen mit `ss` wer auf welchem Port lauscht, öffnen gezielt einen Port in firewalld und lernen SELinux als zweite Schutzschicht kennen.
> **Erfolg erkennst du an:** Du kannst erklären, über welche Karte ein Paket die VM verlässt (`ip route get`), und weißt, warum der Browser `http://192.168.56.10` erst nach der firewalld-Freigabe sieht.

### Netzwerk

```bash
ip -br addr                 # Kurzform aller Schnittstellen
ip route                    # Routing-Tabelle – wo ist das Default-Gateway?
nmcli connection show       # Verbindungsprofile von NetworkManager
cat /etc/resolv.conf        # DNS-Server
ping -c 3 192.168.56.1      # Arbeitsplatz
ping -c 3 redhat.com        # Internet über NAT-Karte
dig +short redhat.com       # DNS-Auflösung
ss -tulpn                   # wer lauscht auf welchem Port? (t=TCP u=UDP l=listen p=Prozess n=numerisch)
```

**Aufgabe 7.1:** Zeichne die zwei Netzwerkkarten der VM mit IP, Netz und Gateway auf. Über welche Karte geht ein `ping 8.8.8.8`? (`ip route get 8.8.8.8`)

**Wichtige Begriffe für Tag 4** (hier nur einführen):

- **Port:** „Tür“ eines Dienstes (80 HTTP, 443 HTTPS, 22 SSH, 6379 Redis, 9392 Greenbone-Web)
- **NAT (Network Address Translation):** ein Gerät schreibt Absender- (SNAT/MASQUERADE) oder Zieladressen (DNAT) um. Beispiel heute schon: Die VM kommt über die NAT-Karte des Hypervisors ins Internet – der Router „versteckt“ die VM hinter seiner IP. **Docker macht morgen dasselbe für Container.**
- **Paketfilter:** Im Kernel arbeitet **netfilter**; konfiguriert über `nftables` (modern) bzw. `iptables` (älter). RHEL 9 verwendet **nftables**, `firewalld` ist die bequeme Oberfläche darüber.

### firewalld

```bash
sudo firewall-cmd --state                             # läuft firewalld?
sudo firewall-cmd --get-active-zones                  # welche Zone gilt für welche Schnittstelle?
sudo firewall-cmd --list-all                          # alles, was in der aktiven Zone erlaubt ist (Dienste, Ports)
sudo dnf -y install httpd && sudo systemctl start httpd  # Webserver installieren und starten (zum Testen der Firewall)
# Vom Arbeitsplatz: Browser http://192.168.56.10  → geht NICHT. Warum?
sudo firewall-cmd --add-service=http                  # nur bis Neustart/Reload
sudo firewall-cmd --permanent --add-service=http      # dauerhaft
sudo firewall-cmd --reload                            # --permanent-Regeln in die laufende Firewall übernehmen
sudo nft list ruleset | less                          # was firewalld daraus macht
sudo systemctl disable --now httpd ; sudo firewall-cmd --permanent --remove-service=http ; sudo firewall-cmd --reload  # Aufräumen: Webserver aus, Freigabe dauerhaft entfernen, neu laden
```

> **Vorschau Tag 4:** Ports, die Docker veröffentlicht (`-p 8080:80`), sind von außen erreichbar, **obwohl** firewalld sie nicht freigibt – Docker schreibt eigene NAT-Regeln vor die firewalld-Regeln. Das wird dort nachgewiesen.

### SELinux (Grundlagen)

- **SELinux** = zusätzliche Zugriffskontrolle (Mandatory Access Control). Selbst root-Prozesse dürfen nur das, was die Richtlinie erlaubt.
- Jede Datei und jeder Prozess hat ein **Label** (Kontext).

```bash
getenforce                         # Enforcing (so soll es bleiben!)
ls -Z ~/uebung/tag1/gruss.txt      # unconfined_u:object_r:user_home_t:s0
ps -eZ | grep sshd                 # -Z: SELinux-Kontext der Prozesse anzeigen (sshd läuft als sshd_t)
sudo ausearch -m avc -ts recent    # SELinux-Verweigerungen anzeigen
```

> **Merke für Tag 2/5:** Container laufen mit dem Label `container_t` und dürfen nur Dateien mit dem Label `container_file_t` lesen. Deshalb hängt man Host-Verzeichnisse mit `:Z` bzw. `:z` ein. **SELinux nie abschalten**, sondern Labels korrekt setzen.

---

## Weiterlesen

Öffentliche Quellen zum Vertiefen (DE = Deutsch, EN = Englisch):

- **Red Hat: Offizielle Handbücher zu RHEL 9** (EN), die verbindliche Referenz für unser System:
  - [Configuring basic system settings](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html-single/configuring_basic_system_settings/index): Dienste mit systemd, Benutzer, Zeit, Logs
  - [Managing software with the DNF tool](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html-single/managing_software_with_the_dnf_tool/index): Pakete, Repositories, Updates
  - [Configuring and managing networking](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html-single/configuring_and_managing_networking/index): NetworkManager, `nmcli`, Routen
  - [Configuring firewalls and packet filters](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html-single/configuring_firewalls_and_packet_filters/index): firewalld und nftables, inkl. NAT
  - [Using SELinux](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html-single/using_selinux/index): Modi, Labels, Booleans, Fehlersuche mit `ausearch`
  - [Securing networks](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html-single/securing_networks/index): u. a. OpenSSH sicher einrichten
- [The Linux Command Line](https://linuxcommand.org/tlcl.php) (EN, kostenloses Buch von William Shotts): Shell, Dateien, Rechte, Prozesse von Grund auf, ideal zum Nacharbeiten
- [ubuntuusers: Einführung in die Shell](https://wiki.ubuntuusers.de/Shell/Einf%C3%BChrung/) (DE): Grundbefehle verständlich erklärt, gilt fast vollständig auch für RHEL
- [ubuntuusers: Rechte](https://wiki.ubuntuusers.de/Rechte/) (DE): Benutzer, Gruppen, `chmod` und die Zahlenschreibweise
- [ubuntuusers: SSH](https://wiki.ubuntuusers.de/SSH/) (DE): Schlüssel, Konfiguration, Tunnel
- [Rocky Linux Docs: Learning SELinux](https://docs.rockylinux.org/guides/security/learning_selinux/) (EN): Labels, Booleans, Fehlersuche; Rocky ist binärkompatibel zu RHEL
- [Rocky Linux Docs: firewalld für Einsteiger](https://docs.rockylinux.org/guides/security/firewalld-beginners/) (EN): Zonen, Dienste, Ports, `--permanent`
- [firewalld-Dokumentation](https://firewalld.org/documentation/) (EN): offizielle Referenz
- [systemd.service](https://www.freedesktop.org/software/systemd/man/latest/systemd.service.html) (EN): Aufbau von Dienst-Dateien, Referenz für Tag 6 und 7

## Kontrollfragen Tag 1

1. Was ist der Unterschied zwischen `>` und `>>`?
2. Was bedeutet `chmod 640 datei`? Wer darf was?
3. Mit welchem Befehl siehst du, welcher Prozess auf Port 22 lauscht?
4. Wie startest du einen Dienst und sorgst dafür, dass er nach einem Neustart wieder läuft – in **einem** Befehl?
5. Wo findest du die Logs eines Dienstes, wenn er nicht startet?
6. Erkläre NAT in zwei Sätzen mit dem Beispiel „VM geht ins Internet“.
7. Warum schaltet man SELinux nicht einfach ab?

## Tagesabschluss

- Eselsbrücken zu Tag 1 wiederholen (Kapitel „Eselsbrücken – Befehle, die hängen bleiben“)
- Tageslog `~/tageslog.md` mit allen neuen Befehlen ergänzen
- VM herunterfahren (`sudo poweroff`), **Snapshot `t1-basis`**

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

```text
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

```text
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

```text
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

- Eselsbrücken zu Tag 2 wiederholen (Kapitel „Eselsbrücken – Befehle, die hängen bleiben“)

```bash
docker compose -p demo down        # Compose-Demo abbauen (Volumes bleiben)
docker compose -p skalieren down 2>/dev/null  # Skalier-Beispiel abbauen; 2>/dev/null verschluckt die Meldung, falls es schon weg ist
docker rm -f $(docker ps -aq)      # alle Übungscontainer löschen (Achtung: wirklich alle!)
```

Tageslog ergänzen, Snapshot `t2-docker`.

# Tag 3 – Kubernetes-Grundlagen (Hands-on mit k3s)

**Schritt 1 (Teil 3/3)** · System: VM1 `lab-docker`

## Lernziele

- Erklären, **wofür** Kubernetes da ist und wie es sich zu Docker/Podman verhält
- Ein Ein-Knoten-Cluster (k3s) aufsetzen
- Pods, Deployments, Services, Namespaces, ConfigMaps mit `kubectl` und YAML verwalten
- **Shell in einem Pod** öffnen, Logs lesen, Fehler finden
- Skalieren, Self-Healing und Rolling Updates beobachten
- Einordnen, warum Greenbone in dieser Schulung mit Compose/Podman und nicht in Kubernetes betrieben wird

## Zeitplan

| Zeit | Block |
|---|---|
| 09:00 | Wiederholung Tag 2: TN startet ohne Vorlage einen nginx, öffnet eine Shell, zeigt Logs |
| 09:20 | Theorie: Orchestrierung, Kubernetes-Architektur und -Objekte |
| 10:15 | Hands-on 1: k3s installieren, Cluster erkunden |
| 11:00 | Hands-on 2: Pods, `kubectl exec`, Logs |
| 12:00 | Mittag |
| 13:00 | Hands-on 3: Deployments, Skalieren, Self-Healing, Rolling Update |
| 14:00 | Hands-on 4: Services und Netzwerk im Cluster |
| 14:45 | Hands-on 5: Namespaces, ConfigMap, Secret, Überblick |
| 15:30 | Hands-on 6: Fehlersuche-Parcours |
| 16:00 | Kontrollfragen, k3s deinstallieren, Snapshot `t3-k8s` |

---

## Theorie (55 min)

### Warum Orchestrierung?

Docker startet Container auf **einem** Host. In Produktion braucht man:
Verteilung auf viele Server, Neustart bei Ausfall, Skalierung, Rolling Updates ohne Ausfall, Service Discovery, Lastverteilung, zentrale Konfiguration und Secrets.
→ **Kubernetes (K8s)** ist der De-facto-Standard dafür. Man beschreibt den **Soll-Zustand** (YAML), Kubernetes sorgt dauerhaft dafür, dass der **Ist-Zustand** dem entspricht („Reconciliation Loop“).

### Architektur

```text
┌──────────────────────── Control Plane ─────────────────────────┐
│ kube-apiserver ◄── kubectl (du)                                │
│ etcd (Datenbank des Soll-Zustands)                             │
│ scheduler (welcher Pod auf welchen Node)                       │
│ controller-manager (sorgt für Soll = Ist)                      │
└────────────────────────────────────────────────────────────────┘
          │                               │
┌──── Worker-Node 1 ─────┐      ┌──── Worker-Node 2 ─────┐
│ kubelet                │      │ kubelet                │
│ Container-Runtime      │      │ Container-Runtime      │
│ (containerd / CRI-O)   │      │                        │
│ kube-proxy             │      │ kube-proxy             │
│  [Pod][Pod][Pod]       │      │  [Pod][Pod]            │
└────────────────────────┘      └────────────────────────┘
```

**k3s** = leichtgewichtiges, zertifiziertes Kubernetes von SUSE/Rancher, alles in einem Binary – ideal für Labor und Edge. In k3s ist eine VM gleichzeitig Control Plane und Worker.

### Verhältnis zu Docker

- Kubernetes nutzt **nicht** Docker, sondern spricht über das **CRI** mit containerd oder CRI-O (seit K8s 1.24 kein „dockershim“ mehr).
- **Images sind dieselben** (OCI-Standard): Was mit `docker build` gebaut wurde, läuft in Kubernetes und in Podman.
- Red Hats Kubernetes-Distribution heißt **OpenShift** (nutzt CRI-O; CRI-O und Podman teilen sich Bibliotheken).

### Die wichtigsten Objekte

| Objekt | Zweck | Docker-Entsprechung |
|---|---|---|
| **Pod** | kleinste Einheit; 1..n Container, die sich Netzwerk (IP) und ggf. Volumes teilen | Container (bzw. Podman-Pod, Tag 5) |
| **Deployment** | hält N identische Pods am Leben, macht Rolling Updates | `docker compose up --scale` + Restart-Policy |
| **ReplicaSet** | vom Deployment erzeugt, zählt Pods | – |
| **Service** | stabile IP + DNS-Name + Lastverteilung vor Pods | Dienstname im Compose-Netz |
| **Service-Typen** | `ClusterIP` (intern), `NodePort` (Port 30000–32767 auf jedem Node), `LoadBalancer` | `-p` Port-Publishing |
| **Namespace** | logische Trennung (Projekte, Teams) | Compose-Projekt |
| **ConfigMap / Secret** | Konfiguration / vertrauliche Werte | `environment:`, `.env` |
| **PersistentVolumeClaim** | Speicheranforderung | Volume |
| **Ingress** | HTTP-Routing von außen (Hostname/Pfad) | Reverse Proxy (nginx) |

### Warum betreiben wir Greenbone nicht in Kubernetes?

Greenbone liefert für die Community Edition **offiziell** eine Compose-Datei, keinen Helm-Chart. Der Scanner braucht Raw-Sockets (`NET_RAW`, `NET_ADMIN`) und scannt aus dem Pod-Netz heraus durch mehrere NAT-Ebenen – das ist möglich, aber für den Einstieg unnötig komplex. Kubernetes-Wissen ist trotzdem wichtig: Podman kann Kubernetes-YAML direkt ausführen (Tag 5), und in vielen Firmen laufen Scan-Ziele in Kubernetes.

---

## Hands-on 1 – k3s installieren

> **Wozu?** Kubernetes selbst erleben, um zu verstehen, was Orchestrierung über Docker hinaus leistet und warum wir Greenbone trotzdem nicht damit betreiben.
> **Was passiert?** firewalld für Pod- und Service-Netz vorbereiten und k3s (eine schlanke Kubernetes-Distribution) mit einem Befehl installieren.
> **Erfolg erkennst du an:** `kubectl get nodes` zeigt `lab-docker` als `Ready`.

```bash
# Firewall für k3s vorbereiten (Pod- und Service-Netz vertrauen, API-Port öffnen)
sudo firewall-cmd --permanent --add-port=6443/tcp             # API-Port von Kubernetes (kubectl spricht mit ihm)
sudo firewall-cmd --permanent --add-port=30000-32767/tcp      # NodePorts für Zugriff vom Arbeitsplatz
sudo firewall-cmd --permanent --zone=trusted --add-source=10.42.0.0/16   # Pods
sudo firewall-cmd --permanent --zone=trusted --add-source=10.43.0.0/16   # Services
sudo firewall-cmd --reload                                               # dauerhafte Regeln aktivieren

# Installation (installiert auch das Paket k3s-selinux)
curl -sfL https://get.k3s.io | sh -s - --write-kubeconfig-mode 644  # Installationsskript holen und ausführen; kubeconfig für alle lesbar (nur Labor!)
sudo systemctl status k3s            # k3s läuft als normaler systemd-Dienst
kubectl get nodes -o wide            # STATUS Ready nach ca. 30–60 s
kubectl version                      # Version von kubectl und vom Cluster (API-Server)
```

> `curl … | sh` führt ein Skript aus dem Internet aus. In Produktion: Skript vorher herunterladen und lesen. Gute Gelegenheit, das anzusprechen.

Bash-Vervollständigung und Kurzform:

```bash
echo 'source <(kubectl completion bash)' >> ~/.bashrc  # Tab-Vervollständigung für kubectl bei jeder Anmeldung laden
echo 'alias k=kubectl' >> ~/.bashrc             # Kurzform k statt kubectl
echo 'complete -o default -F __start_kubectl k' >> ~/.bashrc  # Vervollständigung auch für die Kurzform k
source ~/.bashrc                                # .bashrc sofort neu einlesen, ohne neu anzumelden
```

Cluster erkunden:

```bash
kubectl get namespaces               # Namespaces = logische Bereiche im Cluster
kubectl get pods -A                  # -A = alle Namespaces – die "Systemcontainer" von k3s
kubectl get all -n kube-system       # alles im Namespace kube-system (DNS, Ingress, Metriken)
kubectl describe node lab-docker | less  # Details zum Node: Kapazität, belegte Ressourcen, Pods
kubectl api-resources | less         # welche Objekttypen gibt es?
kubectl explain pod.spec.containers | less   # eingebaute Doku zu jedem YAML-Feld
sudo k3s crictl ps                   # die Container darunter (containerd) – NICHT in "docker ps"!
docker ps                            # Docker sieht die k3s-Container nicht: anderer Container-Runtime
```

> **Aha-Moment:** Auf diesem Host laufen jetzt **zwei** Container-Runtimes nebeneinander (dockerd und das containerd von k3s), die nichts voneinander wissen. Überblick heißt also auch: wissen, *welches* Werkzeug welche Container verwaltet.

## Hands-on 2 – Pods, Shell im Pod, Logs

> **Wozu?** Der Pod ist die kleinste Einheit in Kubernetes – das Gegenstück zum Container bei Docker. Shell und Logs funktionieren fast gleich, nur mit `kubectl`.
> **Was passiert?** Pods erst imperativ, dann deklarativ per YAML anlegen, beschreiben (`describe`), Logs lesen, eine Shell öffnen, einen Pod mit zwei Containern ansehen.
> **Erfolg erkennst du an:** Du kannst einen Pod aus einer Datei anlegen und in ihm `curl localhost` ausführen.

Imperativ (schnell, zum Ausprobieren):

```bash
kubectl run testpod --image=docker.io/library/nginx:1.27  # einzelnen Pod direkt starten (ohne YAML)
kubectl get pods -o wide             # IP aus 10.42.0.0/16
kubectl describe pod testpod         # Events unten lesen!
kubectl logs testpod                 # Ausgabe des Containers (wie docker logs)
kubectl exec -it testpod -- bash     # "--" trennt kubectl-Optionen vom Befehl
  curl -s localhost | head -3 ; exit  # im Pod: Startseite abrufen, dann Shell verlassen
kubectl exec testpod -- cat /etc/hostname  # einzelner Befehl im Pod, ohne Shell
kubectl delete pod testpod           # Pod löschen – er kommt NICHT wieder (kein Deployment dahinter)
```

Deklarativ (so arbeitet man richtig): `material/k8s/01-pod.yaml`

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: werkzeug
  labels:
    app: werkzeug
spec:
  containers:
    - name: shell
      image: docker.io/library/alpine:3.20
      command: ["sleep", "infinity"]
```

```bash
cd ~/material/k8s                            # Ordner mit den Manifesten
kubectl apply -f 01-pod.yaml                 # Objekt aus der YAML-Datei anlegen bzw. auf diesen Stand bringen
kubectl get pod werkzeug -o yaml | less      # was Kubernetes daraus gemacht hat
kubectl exec -it werkzeug -- sh              # Shell im Pod (Alpine: sh statt bash)
```

**Mehrere Container in einem Pod** (`02-pod-zwei-container.yaml`): Container teilen sich die IP und erreichen sich über `localhost`.

```bash
kubectl apply -f 02-pod-zwei-container.yaml   # Pod mit zwei Containern anlegen
kubectl exec -it duo -c helfer -- sh          # -c wählt den Container im Pod
  wget -qO- http://localhost                  # erreicht nginx im ANDEREN Container
  exit                                        # Shell verlassen
kubectl logs duo -c web                       # -c: Logs genau eines Containers im Pod
```

## Hands-on 3 – Deployments, Skalieren, Self-Healing, Rolling Update

> **Wozu?** Hier zeigt Kubernetes seine Stärke: Es hält einen gewünschten Zustand selbst aufrecht.
> **Was passiert?** Ein Deployment mit drei Replikaten anlegen, einen Pod löschen und zusehen, wie Kubernetes ihn ersetzt, skalieren und eine neue Version ohne Ausfall ausrollen.
> **Erfolg erkennst du an:** Nach dem Löschen eines Pods steht nach Sekunden wieder die volle Anzahl da, und das Update läuft Pod für Pod durch.

`material/k8s/03-deployment.yaml`:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  labels: { app: web }
spec:
  replicas: 3
  selector:
    matchLabels: { app: web }
  template:
    metadata:
      labels: { app: web }
    spec:
      containers:
        - name: nginx
          image: docker.io/library/nginx:1.26
          ports:
            - containerPort: 80
          resources:
            requests: { cpu: 50m, memory: 32Mi }
            limits:   { cpu: 200m, memory: 128Mi }
          readinessProbe:
            httpGet: { path: /, port: 80 }
```

```bash
kubectl apply -f 03-deployment.yaml           # Deployment anlegen (erzeugt ReplicaSet und 3 Pods)
kubectl get deploy,rs,pods -l app=web -o wide  # Deployment, ReplicaSet und Pods mit Label app=web, -o wide zeigt Node und IP

# Self-Healing: zweites Terminal mit  kubectl get pods -l app=web -w
kubectl delete pod <einer der web-Pods>       # sofort entsteht ein neuer

# Skalieren
kubectl scale deployment web --replicas=5     # Soll-Zustand auf 5 Pods ändern
kubectl get pods -l app=web                   # -l: nur Pods mit diesem Label

# Rolling Update auf neue Version
kubectl set image deployment/web nginx=docker.io/library/nginx:1.27  # neues Image setzen → Kubernetes tauscht die Pods nacheinander aus
kubectl rollout status deployment/web         # wartet und zeigt den Fortschritt des Austauschs
kubectl rollout history deployment/web        # bisherige Versionen (Revisionen) des Deployments
kubectl rollout undo deployment/web           # zurück auf 1.26
```

**Skalieren: Compose (Tag 2) und Kubernetes im Vergleich**

| | Docker Compose | Kubernetes |
|---|---|---|
| Befehl | `docker compose up -d --scale app=3` | `kubectl scale deployment web --replicas=3` |
| dauerhaft in der Datei | `deploy: replicas: 3` | `spec.replicas: 3` |
| Instanz fällt aus | bleibt weg bis zum nächsten `up` | wird **sofort** ersetzt (ReplicaSet zählt ständig nach) |
| Verteilung der Anfragen | Container-DNS liefert alle IPs, ein Verteiler (nginx) davor | **Service** mit einer festen IP verteilt selbst |
| über mehrere Server | nein, alles auf **einem** Host | ja, Pods landen auf verschiedenen Nodes |
| automatisch nach Last | nein | ja, mit `HorizontalPodAutoscaler` (`kubectl autoscale deployment web --min=2 --max=10 --cpu-percent=70`) |

In beiden Welten gilt dieselbe Grenze: Nur **zustandslose** Dienste lassen sich ohne Umbau vervielfachen. Eine Datenbank mit `replicas: 3` ergibt drei getrennte Datenbanken, nicht eine schnellere.

**Aufgabe 3.1:** Setze das Image auf eine nicht existierende Version (`nginx:9.99`). Was zeigt `kubectl get pods`? Finde mit `kubectl describe pod` die Ursache (`ErrImagePull` / `ImagePullBackOff`). Warum bleibt die Anwendung trotzdem erreichbar? Repariere es mit `rollout undo`.

## Hands-on 4 – Services und Netzwerk im Cluster

> **Wozu?** Pods kommen und gehen, ihre IPs ändern sich. Ein Service gibt ihnen eine feste Adresse und verteilt die Last – das Gegenstück zu Dockers Container-DNS und `-p`.
> **Was passiert?** ClusterIP-Service (intern, per DNS-Name) und NodePort-Service (von außen) anlegen und die Lastverteilung sichtbar machen.
> **Erfolg erkennst du an:** Aus dem Werkzeug-Pod antworten wechselnde Pods, und `http://192.168.56.10:30080` funktioniert vom Arbeitsplatz.

`material/k8s/04-service.yaml` – ClusterIP **und** NodePort:

```bash
kubectl apply -f 04-service.yaml           # Services anlegen (ClusterIP und NodePort)
kubectl get svc,endpoints                  # Services und die Pod-IPs dahinter (Endpoints)
kubectl exec -it werkzeug -- sh            # Shell im Werkzeug-Pod
  wget -qO- http://web-intern              # DNS-Name des Service
  nslookup web-intern.default.svc.cluster.local   # → 10.43.x.x (Service-IP, virtuell); voller Name = <service>.<namespace>.svc.cluster.local
  for i in 1 2 3 4 5 6; do wget -qO- http://web-intern/hostname.txt 2>/dev/null; done  # sechsmal abrufen: verschiedene Pods antworten
  exit                                       # Shell verlassen
curl http://192.168.56.10:30080              # NodePort von außen bzw. vom Arbeitsplatz im Browser
```

Damit jeder Pod seinen Namen ausgibt (Lastverteilung sichtbar machen):

```bash
for p in $(kubectl get pods -l app=web -o name); do  # für jeden web-Pod (Namen von kubectl) …
  kubectl exec $p -- sh -c 'hostname > /usr/share/nginx/html/hostname.txt'  # … seinen Hostnamen in eine Datei der Webseite schreiben
done                                            # Ende der Schleife
```

**Netzwerk-Ebenen im Überblick** (wird an Tag 4 für Docker vertieft):

| Ebene | Adressbereich (k3s) | erreichbar von |
|---|---|---|
| Pod-IP | 10.42.0.0/16 | im Cluster |
| Service-IP (ClusterIP) | 10.43.0.0/16 | im Cluster, stabil, Lastverteilung |
| NodePort | Node-IP:30000–32767 | von außen, per **DNAT** auf einen Pod |

```bash
sudo nft list ruleset 2>/dev/null | grep -m3 30080   # auch Kubernetes arbeitet mit NAT-Regeln (KUBE-EXT-…)
# Warnungen wie "XT target MASQUERADE not found" sind harmlos: nft kann einzelne iptables-Regeln nur nicht anzeigen
```

## Hands-on 5 – Namespaces, ConfigMap, Secret, Überblick

> **Wozu?** Konfiguration und Passwörter gehören nicht ins Image. Namespaces trennen Projekte voneinander.
> **Was passiert?** Einen Namespace anlegen, Konfiguration und ein Secret in einen Pod geben und mit `kubectl get … -A` den Überblick behalten.
> **Erfolg erkennst du an:** Der Pod zeigt den Wert aus der ConfigMap und das Passwort aus dem Secret, und du weißt, warum base64 keine Verschlüsselung ist.

```bash
kubectl create namespace kurs                   # eigenen Namespace anlegen
kubectl apply -n kurs -f 05-configmap-secret.yaml  # -n: in diesen Namespace anwenden
kubectl get all -n kurs                         # alles im Namespace kurs
kubectl exec -n kurs -it konfig-demo -- sh -c 'echo $BEGRUESSUNG; cat /etc/geheim/passwort'  # Wert aus ConfigMap (Umgebungsvariable) und Secret (Datei) im Pod ausgeben
kubectl get secret -n kurs lab-secret -o jsonpath='{.data.passwort}' | base64 -d ; echo  # Secret auslesen und base64 zurückwandeln; echo für den Zeilenumbruch
```

> Secrets sind nur **base64-kodiert, nicht verschlüsselt** – Zugriff über RBAC schützen.

Den Überblick behalten in Kubernetes:

```bash
kubectl get pods -A -o wide                                  # alle Pods aller Namespaces mit Node und IP
kubectl get pods -A --field-selector=status.phase!=Running   # Problemkinder
kubectl get events -A --sort-by=.lastTimestamp | tail -20  # letzte 20 Ereignisse im Cluster, nach Zeit sortiert
kubectl top pods -A                         # k3s bringt metrics-server mit
kubectl get pods -l app=web --show-labels                    # Labels der Pods anzeigen (darauf filtern -l und Services)
kubectl config set-context --current --namespace=kurs        # Standard-Namespace setzen
```

**Bonus:** Das Terminal-UI **k9s** (https://k9scli.io) installieren und ausprobieren – `:pods`, `/` filtern, `s` = Shell, `l` = Logs.

## Hands-on 6 – Fehlersuche-Parcours

> **Wozu?** Fehlersuche ist die wichtigste Fähigkeit im Betrieb. Die Reihenfolge Status → Events → Logs gilt bei Docker und Podman genauso.
> **Was passiert?** Drei absichtlich kaputte Pods untersuchen, die Ursache finden, die YAML-Datei korrigieren und erneut anwenden.
> **Erfolg erkennst du an:** Alle drei Pods laufen, und du kannst für jeden die Ursache in einem Satz nennen.

```bash
kubectl apply -f 06-kaputt.yaml                 # drei absichtlich kaputte Pods anlegen
kubectl get pods -n parcours                    # Zustand ansehen: STATUS und RESTARTS lesen
```

Drei Pods sind kaputt. Für jeden: Ursache finden (`describe`, `logs`, `logs --previous`, `get events`), Datei korrigieren, erneut `apply`. Erwartete Ursachen: falscher Image-Name, Container beendet sich sofort (CrashLoopBackOff), zu wenig Speicher (OOMKilled). Lösungen in „Lösungen (für den Trainer)“.

## Abschluss: k3s deinstallieren

> **Wozu?** k3s und Docker schreiben beide Regeln in den Paketfilter und brauchen RAM. Für Greenbone an Tag 4 soll VM1 aufgeräumt sein.
> **Was passiert?** k3s mit seinem Deinstallationsskript entfernen, die firewalld-Freigaben zurücknehmen und Docker neu starten, damit es seine Regeln neu anlegt.
> **Erfolg erkennst du an:** `kubectl` gibt es nicht mehr, und `docker run --rm hello-world` läuft weiter.

k3s und Docker schreiben beide NAT-Regeln und kosten RAM. Für Tag 4 (Greenbone braucht viel RAM) wird k3s entfernt:

```bash
/usr/local/bin/k3s-uninstall.sh        # k3s samt Pods und Daten entfernen (Skript vom Installer)
sudo firewall-cmd --permanent --remove-port=6443/tcp --remove-port=30000-32767/tcp  # Firewall-Freigaben von k3s wieder entfernen …
sudo firewall-cmd --permanent --zone=trusted --remove-source=10.42.0.0/16 --remove-source=10.43.0.0/16  # … und die vertrauten Netze
sudo firewall-cmd --reload             # übernehmen
sudo systemctl restart docker          # Docker legt seine Regeln neu an
docker run --rm hello-world            # Docker funktioniert noch
```

## Weiterlesen

Öffentliche Quellen zum Vertiefen (DE = Deutsch, EN = Englisch):

- [Kubernetes: Überblick](https://kubernetes.io/de/docs/concepts/overview/) (DE): Was Kubernetes ist und was nicht
- [Kubernetes-Grundlagen, interaktives Tutorial](https://kubernetes.io/de/docs/tutorials/kubernetes-basics/) (DE): Deployment, Service, Skalieren Schritt für Schritt
- [Konzepte](https://kubernetes.io/docs/concepts/) (EN): Pods, Workloads, Services, Speicher im Detail
- [Service](https://kubernetes.io/docs/concepts/services-networking/service/) (EN): ClusterIP, NodePort, LoadBalancer, DNS-Namen
- [Pods debuggen](https://kubernetes.io/docs/tasks/debug/debug-application/debug-pods/) (EN): offizielle Fehlersuche zu Pending, CrashLoopBackOff und Co.
- [kubectl Quick Reference](https://kubernetes.io/docs/reference/kubectl/quick-reference/) (EN): der offizielle Spickzettel
- [k3s-Dokumentation](https://docs.k3s.io/) (EN): Installation, Netz, Deinstallation unserer Kubernetes-Variante

## Kontrollfragen Tag 3

1. Was ist der Unterschied zwischen einem Pod und einem Container?
2. Du löschst einen Pod eines Deployments. Was passiert und warum?
3. Wie öffnest du eine Shell im Container `helfer` des Pods `duo`?
4. Wofür braucht man einen Service, wenn Pods doch eigene IPs haben?
5. Was ist der Unterschied zwischen ClusterIP und NodePort?
6. Warum zeigt `docker ps` die k3s-Container nicht an?
7. Nenne zwei Befehle, mit denen du herausfindest, warum ein Pod nicht startet.

## Tagesabschluss

- Eselsbrücken zu Tag 3 wiederholen (Kapitel „Eselsbrücken – Befehle, die hängen bleiben“)

Tageslog ergänzen, Snapshot `t3-k8s`.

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

```text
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

```text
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

```text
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

- Eselsbrücken zu Tag 4 wiederholen (Kapitel „Eselsbrücken – Befehle, die hängen bleiben“)
- Ziel-Container **laufen lassen** (`restart: unless-stopped` → sie starten auch nach einem Neustart wieder)
- Greenbone-Stack unter Docker stoppen, um RAM zu sparen: `gb stop` (Daten bleiben in den Volumes)
- Tageslog, Snapshot `t4-greenbone-docker`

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

```text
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
sudo dnf -y install bash-completion tcpdump bind-utils jq git  # Werkzeuge wie an Tag 1 auf VM1
podman version                              # Version von Client und Bibliothek – es gibt keinen Server-Teil
podman info | less                          # rootless? Speicherpfad? Netzwerk-Backend?
podman info --format '{{.Host.NetworkBackend}} {{.Host.OCIRuntime.Name}} rootless={{.Host.Security.Rootless}}'  # Netz-Backend, Laufzeit und ob man rootless arbeitet
```

Die bekannten Befehle – diesmal **ohne sudo und ohne Daemon**:

```bash
podman run -d --name web1 -p 8080:80 docker.io/library/nginx:1.27  # derselbe Befehl wie bei Docker, nur ohne sudo und ohne Daemon
podman ps                                   # läuft? (nur die Container DIESES Benutzers)
curl localhost:8080                         # Port 8080 antwortet
podman logs web1                            # Ausgabe des Containers
podman exec -it web1 bash                   # Shell im Container – genau wie bei Docker
  cat /etc/os-release ; exit                # im Container: Betriebssystem anzeigen, dann zurück
podman exec -it -u root web1 bash                              # Shell als root im Container (bleibt rootless: root im Container ≠ root auf dem Host)
podman run -it --rm registry.access.redhat.com/ubi9/ubi bash   # Red Hats Universal Base Image
  dnf -y install procps-ng && ps aux ; exit                    # im UBI-Container: Paket nachinstallieren und Prozesse zeigen, dann zurück
podman stop web1 ; podman rm web1                              # stoppen und löschen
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
podman run -d --name web2 docker.io/library/nginx:1.27-alpine  # ein Container im Hintergrund, um den Elternprozess zu sehen
ps -ef --forest | grep -B1 -A2 conmon                # conmon ist der Elternprozess
```

## Hands-on 3 – rootless vs. rootful

> **Wozu?** Der wichtigste Unterschied zu Docker: Jeder Benutzer hat eigene Container. Für Greenbone an Tag 6 ist das die Grundlage, die Falle ist `sudo podman`.
> **Was passiert?** Container mit und ohne sudo vergleichen, User-Namespaces sichtbar machen (root im Container = `schulung` auf dem Host) und die Grenzen von rootless erleben (Ports unter 1024, Netzwerk über pasta).
> **Erfolg erkennst du an:** Du kannst zeigen, dass `podman ps` und `sudo podman ps` verschiedene Welten sind und welcher Host-Benutzer hinter root im Container steckt.

```bash
podman ps                    # Container von schulung
sudo podman ps               # Container von root – eine VÖLLIG getrennte Welt!
podman images ; sudo podman images              # Images des Benutzers und Images von root: zwei getrennte Listen
```

> **Überblick-Falle Nr. 1 bei Podman:** Jeder Benutzer hat seine eigenen Container, Images, Volumes und Netze. „Mein Container ist weg“ heißt oft: mit bzw. ohne `sudo` gestartet. Deshalb zeigt `container-uebersicht.sh` beide Welten an.

### User-Namespaces (rootless)

```bash
podman run --rm docker.io/library/alpine:3.20 id          # uid=0(root) – im Container
podman run -d --name schlaf docker.io/library/alpine:3.20 sleep 600  # Container, der 10 Minuten schläft
ps -o user,pid,cmd -C sleep                               # auf dem Host: Benutzer schulung!
grep schulung /etc/subuid /etc/subgid                     # zugewiesener UID-Bereich
podman unshare cat /proc/self/uid_map                     # Zuordnung UID im Container → UID auf dem Host
podman rm -f schlaf                                       # entfernen
```

Root im Container ist bei rootless **kein** root auf dem Host → Ausbruch aus dem Container ist deutlich weniger gefährlich.

### Grenzen von rootless

```bash
podman run -d --name web80 -p 80:80 docker.io/library/nginx:1.27-alpine  # Port unter 1024 als normaler Benutzer
# Error: … cannot expose privileged port 80 …
sysctl net.ipv4.ip_unprivileged_port_start          # 1024
```

Netzwerk-Vergleich:

```bash
# rootless: pasta – der Container übernimmt die Adressen des Hosts, kein podman0-Bridge im Host
podman run --rm docker.io/library/alpine:3.20 ip addr           # Schnittstellen im rootless-Container
podman network ls                                               # Netze des Benutzers (podman = Standardnetz)

# rootful: Bridge podman0 + NAT wie bei Docker
sudo podman run --rm docker.io/library/alpine:3.20 ip addr      # 10.88.0.x
sudo podman network ls ; sudo podman network inspect podman         # Netze von root, Details zum Standardnetz (Subnetz 10.88.0.0/16)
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
podman pod create --name webpod -p 8088:80          # Pod anlegen; Ports werden am POD veröffentlicht, nicht am Container
podman run -d --pod webpod --name webpod-nginx docker.io/library/nginx:1.27-alpine  # --pod: Container in den Pod stecken
podman run -d --pod webpod --name webpod-helfer docker.io/library/alpine:3.20 sleep infinity  # zweiter Container im selben Pod (teilt IP und localhost)
podman pod ps                                       # Pods mit Anzahl der Container
podman ps --pod                                     # Spalte POD NAME (plus "<id>-infra" = Infra-Container)
podman exec -it webpod-helfer sh -c 'wget -qO- http://localhost | head -3'   # über localhost!
curl localhost:8088                                                          # der Pod antwortet auf dem veröffentlichten Port
```

Von Podman nach Kubernetes – und zurück:

```bash
podman kube generate webpod > webpod.yaml          # Pod als Kubernetes-YAML exportieren
less webpod.yaml                                   # gültiges Kubernetes-Manifest (vgl. Tag 3)
podman pod rm -f webpod                            # Warnung "StopSignal SIGTERM failed … SIGKILL" ist bei sleep-Containern normal
podman kube play webpod.yaml                       # aus YAML wieder starten
podman pod ps                                      # läuft wieder
podman kube down webpod.yaml                                 # alles aus der YAML-Datei wieder entfernen

podman kube play ~/material/k8s/02-pod-zwei-container.yaml   # Manifest von Tag 3 direkt in Podman
podman ps --pod                                              # Container mit zugehörigem Pod
podman kube down ~/material/k8s/02-pod-zwei-container.yaml   # Pod aus dem Manifest von Tag 3 entfernen
```

> Damit ist der Kreis zu Tag 3 geschlossen: Dasselbe YAML läuft in Kubernetes und in Podman.

## Hands-on 5 – Volumes und SELinux unter Podman

> **Wozu?** Podman setzt SELinux immer durch. Wer das nicht kennt, sucht bei einem 403 lange an der falschen Stelle.
> **Was passiert?** Einen Bind-Mount ohne und mit `:Z` testen, die SELinux-Meldung im Audit-Log finden, ein Volume anlegen und als Sicherung exportieren.
> **Erfolg erkennst du an:** Erst 403, nach `:Z` die eigene Seite; `ls -Z` zeigt den geänderten Kontext.

```bash
mkdir -p ~/uebung/tag5/html && echo '<h1>Podman + SELinux</h1>' > ~/uebung/tag5/html/index.html  # Ordner anlegen und eine Seite hineinschreiben
podman run -d --name sel1 -p 8085:80 -v ~/uebung/tag5/html:/usr/share/nginx/html docker.io/library/nginx:1.27-alpine  # Bind-Mount OHNE :Z – unter Podman ist SELinux immer aktiv
curl -s localhost:8085 | head -2           # 403 – SELinux (Podman setzt SELinux immer durch)
sudo ausearch -m avc -ts recent | grep -m2 nginx  # SELinux-Verweigerungen der letzten Minuten, nur die ersten zwei mit nginx
podman rm -f sel1                          # entfernen
podman run -d --name sel1 -p 8085:80 -v ~/uebung/tag5/html:/usr/share/nginx/html:Z docker.io/library/nginx:1.27-alpine  # jetzt mit :Z (Label für diesen Container)
curl -s localhost:8085                                       # klappt
ls -Z ~/uebung/tag5/html                                     # Label des Ordners: container_file_t

podman volume create daten ; podman volume inspect daten     # rootless: ~/.local/share/containers/storage/volumes
podman volume export daten > daten.tar                       # Sicherung eines Volumes (wichtig für Tag 7)
podman rm -f sel1                                            # aufräumen
```

## Hands-on 6 – Compose mit Podman

> **Wozu?** Greenbone kommt als Compose-Datei. Hier sehen wir zum ersten Mal, wie Compose-Dateien unter Podman laufen.
> **Was passiert?** EPEL einbinden, `podman-compose` installieren und die Compose-Demo von Tag 2 unverändert starten. Dabei achten wir darauf, was mit `depends_on`, `restart` und Healthchecks passiert.
> **Erfolg erkennst du an:** `podman compose ps` zeigt die Demo-Dienste, und die Seite antwortet.

```bash
# RHEL 9:
sudo subscription-manager repos --enable codeready-builder-for-rhel-9-$(arch)-rpms  # RHEL: zusätzliche Paketquelle CodeReady Builder (EPEL braucht sie)
sudo dnf -y install https://dl.fedoraproject.org/pub/epel/epel-release-latest-9.noarch.rpm  # EPEL-Paketquelle einrichten (Extra Packages for Enterprise Linux)
# Rocky Linux 9 / AlmaLinux 9 stattdessen:
#   sudo dnf -y install epel-release && sudo crb enable
sudo dnf -y install podman-compose              # podman-compose aus EPEL
podman compose version          # "podman compose" ruft den installierten Provider auf
```

Die Compose-Demo von Tag 2 unverändert mit Podman:

```bash
cp -r ~/material/compose-demo ~/uebung/tag5/ && cd ~/uebung/tag5/compose-demo  # Compose-Demo von Tag 2 kopieren und hineinwechseln
podman compose up -d                            # dieselbe compose.yaml wie an Tag 2, jetzt mit Podman
podman compose ps                               # Zustand der Dienste
podman ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}\t{{.Labels}}'  # mit Labels: auch hier setzt Compose das Projekt-Label
podman compose exec werkzeug sh -c 'apk add -q redis && redis-cli -h cache ping'  # im Werkzeug-Container redis-cli installieren und den Dienst cache anpingen
podman compose logs web                         # Logs des Dienstes web
podman compose down                             # alles wieder abbauen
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
mkdir -p ~/.config/containers/systemd       # Ordner für Quadlet-Dateien des Benutzers
cp ~/material/podman/kursweb.container ~/.config/containers/systemd/  # Quadlet-Datei hineinkopieren
cat ~/.config/containers/systemd/kursweb.container  # lesen: [Container] beschreibt den Container, [Install] den Autostart
systemctl --user daemon-reload              # systemd erzeugt aus der Quadlet-Datei einen Dienst
systemctl --user start kursweb              # Dienst starten → Podman startet den Container
systemctl --user status kursweb             # Zustand des Dienstes
podman ps                                   # Container "kursweb" läuft
curl localhost:8086                         # Seite antwortet
journalctl --user -u kursweb -n 20          # letzte 20 Logzeilen des Dienstes
loginctl enable-linger schulung             # Benutzerdienste laufen auch ohne Anmeldung / nach Reboot
sudo reboot                                 # Neustart: kommt kursweb von selbst wieder?
# nach dem Neustart:
podman ps                                   # kursweb läuft wieder
```

Inhalt von `material/podman/kursweb.container`:

```text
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
sudo dnf -y install cockpit cockpit-podman      # Weboberfläche Cockpit plus Erweiterung für Podman
sudo systemctl enable --now cockpit.socket      # Cockpit startet beim ersten Zugriff auf Port 9090
sudo firewall-cmd --permanent --add-service=cockpit && sudo firewall-cmd --reload  # Port 9090 in der Firewall dauerhaft freigeben und übernehmen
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

- Eselsbrücken zu Tag 5 wiederholen (Kapitel „Eselsbrücken – Befehle, die hängen bleiben“)

`systemctl --user stop kursweb`, Übungscontainer löschen, Tageslog, Snapshot `t5-podman`.

# Tag 6 – Greenbone Community Edition auf Podman

**Schritt 4** · System: VM2 `lab-podman` (Podman **rootless** als Benutzer `schulung`, ohne sudo) · VM1 läuft als Ziel weiter und ist heute zusätzlich **Ansible-Steuerknoten**

## Lernziele

- den Greenbone-Community-Stack mit **rootless Podman** als normaler Benutzer betreiben, ohne sudo
- erklären, wofür **Ansible** da ist (Infrastruktur als Code, agentenlos über SSH, idempotent) und die Begriffe Inventar, Playbook, Play, Task, Modul, Variable, Template, Handler zuordnen
- die Einrichtung von VM2 und die Eigenschaften des Greenbone-Stacks (Projektname, TLS-Einstellungen, Autostart) als **Playbook** von VM1 aus ausrollen, mit `--check --diff` vorab prüfen und die Idempotenz nachweisen
- die einmaligen Admin-Vorbereitungen dafür begründen (Linger, Port 443, Platz in `/home`, Kryptorichtlinie)
- erklären, warum Post-Quanten-Kryptografie schon heute wichtig ist und wo man sie produktiv einsetzen kann
- die Greenbone-Oberfläche auf **TLS 1.3 mit hybridem Post-Quanten-Schlüsselaustausch** festlegen und das nachweisen
- erklären, wie `podman compose` funktioniert (Provider `docker-compose` bzw. `podman-compose`, Podman-API-Socket)
- einen typischen Start-Fehler (Volume-Rechte, Startreihenfolge) an den Logs erkennen und beheben
- den Stack von außen sicher erreichen (SSH-Tunnel), Admin-Passwort setzen, Feed-Status prüfen
- Autostart nach Reboot einrichten, Ressourcen und Container im Blick behalten
- erklären, wie die Greenbone-Container miteinander reden (Unix-Sockets, Netz mit DNS-Namen, gemeinsame Volumes) und es am laufenden Stack nachweisen
- das rootless-Netzwerk nachweisen (eigener Netz-Namespace, pasta, rootlessport) und mit Docker vergleichen
- die Grenzen des Scanners im rootless-Betrieb kennen
- die Erreichbarkeit des Ziels auf VM1 aus dem Scanner-Container heraus prüfen

## Zeitplan

| Zeit | Block |
|---|---|
| 09:00 | Wiederholung Tag 5 (rootless vs. rootful, Quadlet) |
| 09:15 | Theorie: Warum Post-Quanten-Kryptografie? · Theorie: Ansible – Container-Eigenschaften als Code |
| 09:50 | Hands-on 1: Vorbereitung mit Ansible – Steuerknoten VM1, Playbook lesen, Probelauf, Admin-Teil, Kontrolle auf VM2 |
| 10:40 | Hands-on 2: Benutzer-Teil des Playbooks – Images ziehen, Stack starten (**Feed lädt im Hintergrund**), Idempotenz |
| 11:15 | Hands-on 3: Fehlerbild „gvmd startet nicht“ – Diagnose (geführt, bei Zeitnot am Whiteboard) |
| 11:40 | Hands-on 4: Überblick: Container, Volumes, Netz, Ressourcen |
| 12:00 | Mittag |
| 13:00 | Theorie + Hands-on 4b: Wie die Greenbone-Container miteinander reden |
| 13:45 | Hands-on 5: Netzwerk und NAT unter Podman, Scanner → Ziel |
| 14:30 | Hands-on 6: Zugriff per SSH-Tunnel, Passwort, Feed-Status |
| 15:15 | Hands-on 7: Autostart, Neustarttest, Sicherung |
| 16:00 | Kontrollfragen, **Snapshot `t6-greenbone-podman`** (mit geladenem Feed!) |

---

## Theorie – Wie läuft eine Compose-Datei unter Podman? (15 min)

`podman compose` ist ein **Wrapper**. Er ruft einen „Compose-Provider“ auf, und zwar den ersten, den er findet:

1. `docker-compose` (das offizielle Compose von Docker, als Programm oder Plugin unter `/usr/libexec/docker/cli-plugins/`)
2. `podman-compose` (Python-Nachbau aus EPEL)

Wird **`docker-compose`** verwendet, braucht es **keinen Docker-Daemon**. Podman stellt über `podman.socket` eine **Docker-kompatible API** bereit, und `podman compose` setzt dafür automatisch `DOCKER_HOST` auf diesen Socket:

```text
podman compose ──► docker-compose ──(Docker-API)──► /run/user/1000/podman/podman.sock ──► Podman ──► Container
                                                    (Socket des Benutzers, kein root)
```

**Empfehlung für Greenbone:** `docker-compose` als Provider. Es setzt die Compose-Spezifikation vollständig um: Startreihenfolge mit `condition: service_healthy/service_completed_successfully`, `deploy.restart_policy` und Volume-Rechte. Mit `podman-compose` 1.5 (EPEL, Stand Dez. 2026) startet `gvmd` in diesem Stack nicht. Das zeigen wir in Hands-on 3 bewusst als Lernbeispiel.

### Warum rootless?

Der ganze Stack läuft unter dem normalen Benutzer `schulung`. Der TN braucht für den Betrieb **kein sudo**: starten, stoppen, Logs, Shell im Container, Feed-Update, Sicherung. Root ist nur für die einmalige Einrichtung nötig.

- **Sicherheit:** root im Container ist auf dem Host der Benutzer `schulung` bzw. eine unprivilegierte UID aus `/etc/subuid`. Ein Ausbruch aus dem Scanner-Container landet nicht als root auf dem Host.
- **firewalld gilt:** Veröffentlichte Ports sind normale Sockets eines Benutzerprozesses. Die Docker-Falle aus Tag 4 (Ports an der Firewall vorbei) gibt es rootless nicht.
- **Alles an einem Ort:** Images, Volumes und Konfiguration liegen unter `/home/schulung`.

Was rootless anders ist (alles auf EL9 nachgemessen):

| | rootful (root) | rootless (Benutzer) |
|---|---|---|
| Daten | `/var/lib/containers` | `~/.local/share/containers` (Greenbone: ca. 35 GB, **`/home` muss groß genug sein**, siehe Tag 0) |
| Compose-Netz | Bridge im Host, NAT-Regeln im Host (netavark) | Bridge und NAT-Regeln in einem **eigenen Netz-Namespace** des Benutzers, nach außen über **pasta** |
| Veröffentlichte Ports | DNAT-Regeln, **umgehen firewalld** | Prozess `rootlessport` lauscht auf dem Host, **firewalld gilt** |
| Ports < 1024 (nginx: 443) | erlaubt | erst nach `sysctl net.ipv4.ip_unprivileged_port_start=443` |
| Absender-IP beim Ziel | IP von VM2 (MASQUERADE) | IP von VM2 (pasta öffnet die Verbindung als Benutzerprozess) |
| Raw-Pakete des Scanners | gehen unverändert hinaus | pasta übersetzt sie, siehe „Grenzen des Scanners“ in Hands-on 5 |
| Autostart | Systemdienst | **Benutzerdienst** + `loginctl enable-linger` |
| UID im Container 1001 (gvmd) | auf dem Host 1001 | auf dem Host 101000 (aus `/etc/subuid`) |

---

## Theorie – Warum Post-Quanten-Kryptografie? (20 min)

**Das Problem.** Fast jede verschlüsselte Verbindung (HTTPS, SSH, VPN) handelt ihren Sitzungsschlüssel heute mit elliptischen Kurven oder RSA aus (X25519, ECDH, RSA) und weist sich mit Signaturen derselben Familien aus (ed25519, ECDSA, RSA). Ein ausreichend großer Quantencomputer bricht diese Verfahren mit dem **Shor-Algorithmus**. Symmetrische Verfahren wie AES-256 und Hashfunktionen wie SHA-256 schwächt er nur wenig (Grover-Algorithmus), sie bleiben mit ausreichender Schlüssellänge sicher.

**Warum schon heute, obwohl es den Quantencomputer noch nicht gibt?**

- **„Harvest now, decrypt later“:** Wer heute verschlüsselten Verkehr mitschneidet und speichert, kann ihn entschlüsseln, sobald ein Quantencomputer verfügbar ist. Gefährdet ist alles, was über Jahre vertraulich bleiben muss: Personal- und Gesundheitsdaten, Geschäftsgeheimnisse, Zugangsdaten und nicht zuletzt **Schwachstellenberichte**. Ein Greenbone-Bericht ist eine Landkarte der offenen Lücken eines Netzes.
- **Umstellungen dauern Jahre:** Inventar, Tests, Hardware, Partner und Lieferanten. Wer erst anfängt, wenn der Quantencomputer da ist, ist zu spät.
- **Die Standards sind da:** NIST hat im August 2024 die ersten Post-Quanten-Standards veröffentlicht, **FIPS 203 (ML-KEM)** für den Schlüsselaustausch und **FIPS 204 (ML-DSA)** für Signaturen.
- **Die Vorgaben auch:** Nach der EU-Roadmap vom Juni 2025 sollen die Mitgliedstaaten bis Ende 2026 mit dem Umstieg beginnen, Hochrisiko-Systeme und kritische Infrastruktur sollen bis spätestens Ende 2030 umgestellt sein, möglichst viele weitere Systeme bis 2035. Das BSI empfiehlt einen zügigen Umstieg und hybride Verfahren.

**Hybrid = klassisch + Post-Quanten.** `X25519MLKEM768` kombiniert das bewährte X25519 mit ML-KEM-768. Ein Angreifer muss **beide** Verfahren brechen, um an den Sitzungsschlüssel zu kommen. Hybrid ist damit nie schwächer als heute und schützt zusätzlich gegen den Quantencomputer. Deshalb setzen Browser, OpenSSL, OpenSSH und das BSI auf hybride Verfahren.

**Was heute schon geht** (Stand Dez. 2026):

| Bereich | Verfahren | Voraussetzung |
|---|---|---|
| HTTPS (TLS 1.3) | `X25519MLKEM768` | Server mit OpenSSL ab 3.5 (z. B. der nginx im Greenbone-Stack), aktuelle Browser (Chrome, Edge, Firefox, Safari) |
| SSH | `mlkem768x25519-sha256` | OpenSSH ab 9.9 auf beiden Seiten, seit OpenSSH 10.0 Standard (Tag 1) |
| RHEL 9 systemweit | Kryptorichtlinie `DEFAULT:PQ` | aktuelles RHEL 9 (getestet mit Rocky Linux 9.9) |
| Zertifikate, Signaturen | ML-DSA | noch nicht in der öffentlichen Web-PKI, Zertifikate bleiben vorerst klassisch (RSA/ECDSA) |

Damit ist der wichtigste Teil, der **Schlüsselaustausch**, heute schon quantensicher machbar. Signaturen kann ein Angreifer nur im Moment des Verbindungsaufbaus fälschen, nicht nachträglich. Sie sind deshalb weniger dringend.

**In Produktivumgebungen einsetzen – wo immer möglich:**

1. **Inventar:** Welche Systeme sprechen TLS, SSH oder VPN, mit welcher Software in welcher Version? Greenbone hilft dabei, seine Berichte listen die angebotenen TLS-Versionen und Verschlüsselungsverfahren auf.
2. **Priorisieren:** Zuerst Systeme mit langlebig vertraulichen Daten und alles, was aus dem Internet erreichbar ist.
3. **Hybrid einschalten, wo die Software es kann:** Webserver und Reverse-Proxys mit OpenSSL ab 3.5, SSH, auf RHEL die Kryptorichtlinie `DEFAULT:PQ`.
4. **Kompatibilität testen:** Der hybride ClientHello ist größer (ML-KEM-768 bringt gut 1 KB mit) und passt nicht mehr in ein einzelnes Paket. Alte Clients, Firewalls oder Load-Balancer können daran scheitern. Übergangsweise den klassischen Rückfall erlauben (`X25519MLKEM768:X25519`) und beobachten, wie viele Verbindungen schon hybrid laufen. Erst dann streng schalten.
5. **Krypto-Agilität:** Verfahren zentral einstellbar halten (Kryptorichtlinien, Konfigurationsdateien), nicht fest im Code. Der nächste Wechsel kommt bestimmt.
6. **Wo es noch nicht geht:** dokumentieren, beim Hersteller nachfragen und bis dahin anders absichern, zum Beispiel durch Segmentierung oder einen vorgeschalteten Tunnel.

**Im Labor** schalten wir die Oberfläche gleich **streng**: nur TLS 1.3, nur `X25519MLKEM768`. Das geht, weil wir alle Clients kennen (Browser am Arbeitsplatz, `curl` und `openssl` auf der VM).

---

## Theorie – Ansible: Container-Eigenschaften als Code (20 min)

### Wofür ist Ansible da?

Bis gestern haben wir jede Einstellung **von Hand** gemacht: Paket installieren, Linger, sysctl, Kryptorichtlinie, Compose-Datei kopieren, Alias, Autostart-Dienst. Das funktioniert genau einmal gut. Spätestens beim zweiten Scanner, nach einer Neuinstallation oder wenn ein Kollege übernimmt, fehlt ein Schritt oder er ist anders gemacht. Dazu kommt, dass niemand mehr weiß, warum `ssl_ecdh_curve` auf dieser Maschine anders steht als auf der anderen.

**Ansible** beschreibt den **Soll-Zustand** von Maschinen in Textdateien (YAML) und stellt ihn her. Man spricht von **Infrastruktur als Code**:

- **Wiederholbar:** derselbe Lauf ergibt auf jeder VM dasselbe Ergebnis (neue VM2, zweiter Scanner, nach dem Zurücksetzen eines Snapshots).
- **Nachvollziehbar:** Die Datei liegt in Git. Wer hat wann `X25519` erlaubt, und warum? Das steht in der Historie.
- **Idempotent:** Ein zweiter Lauf ändert **nichts**, wenn schon alles stimmt (`changed=0`). Man kann das Playbook also jederzeit gefahrlos erneut ausführen, auch als Prüfung.
- **Agentenlos:** Auf VM2 muss nichts installiert werden außer dem, was ohnehin da ist: **SSH** und **Python**. Ansible verbindet sich per SSH, kopiert kleine Python-Programme (Module) hinüber, führt sie aus und räumt wieder auf.

Abgrenzung: **Compose** beschreibt den Soll-Zustand der **Container** (welche Images, Volumes, Netze). **Ansible** beschreibt den Soll-Zustand der **Maschine drumherum** (Pakete, Benutzer, Dienste, Dateien) und legt dabei auch die Compose-Dateien ab. Beides zusammen ergibt einen Scanner, den man jederzeit neu aufbauen kann.

### Die Begriffe am Beispiel dieser Schulung

```text
 VM1 lab-docker  = Steuerknoten (control node)            VM2 lab-podman = verwalteter Knoten (managed node)
 ┌──────────────────────────────────────┐                 ┌──────────────────────────────────────────────────┐
 │ ~/material/ansible/                  │                 │                                                  │
 │   inventory.ini   WER?  ──────────────┼── SSH (Port 22) ─►  schulung@192.168.56.20                        │
 │   greenbone-podman.yml  WAS?         │   + sudo (-K)    │  Play 1 Admin-Teil  (become: true  → root)       │
 │   templates/*.j2  Vorlagen           │                 │  Play 2 Benutzer-Teil (become: false → schulung) │
 │   ansible.cfg     Einstellungen      │                 │    ~/greenbone/compose.tls-pq.yaml  ← Template   │
 └──────────────────────────────────────┘                 │    ~/.config/systemd/user/greenbone-compose…     │
                                                          └──────────────────────────────────────────────────┘
```

| Begriff | Bedeutung | in unserem Playbook |
|---|---|---|
| **Inventar** | Liste der Maschinen, in Gruppen | `inventory.ini`: Gruppe `[greenbone]` mit `lab-podman` (192.168.56.20), Benutzer `schulung` |
| **Playbook** | YAML-Datei mit einem oder mehreren Plays | `greenbone-podman.yml` |
| **Play** | „Auf diesen Maschinen, mit diesen Rechten, diese Tasks“ | Play 1 Admin-Teil mit `become: true` (sudo), Play 2 Benutzer-Teil **ohne** sudo |
| **Task** | ein Schritt mit Namen | „Linger – Benutzerdienste laufen ohne Anmeldung …“ |
| **Modul** | das Werkzeug, das ein Task benutzt | `dnf`, `copy`, `template`, `systemd`, `get_url`, `lineinfile`, `command` |
| **Variable** | ein benannter Wert, an **einer** Stelle geändert | `gb_tls_groups: X25519MLKEM768`, `gb_project`, `gb_autostart` = die **Eigenschaften des Stacks** |
| **Template** | Datei mit Platzhaltern (Jinja2, `{{ … }}`), Ansible füllt sie aus | `templates/compose.tls-pq.yaml.j2` → `~/greenbone/compose.tls-pq.yaml` |
| **Handler** | Task, der nur läuft, wenn ein anderer etwas **geändert** hat | „Stack aktualisieren“ (`podman compose up -d --remove-orphans`) nach geänderter TLS-Datei |
| **Fakten** | Was Ansible zu Beginn über die Maschine herausfindet | Home-Verzeichnis, UID, CPU, RAM: `ansible lab-podman -m setup` |
| **Tags** | Teile eines Playbooks gezielt ausführen | `--tags admin`, `--tags benutzer` |

### Ergebnis eines Laufs lesen

Jeder Task meldet einen Zustand. Diese Farben lernt man schnell zu lesen:

| Meldung | Bedeutung |
|---|---|
| `ok` (grün) | Soll-Zustand war schon erfüllt, **nichts geändert** |
| `changed` (gelb) | Ansible hat etwas geändert |
| `skipping` (blau) | Bedingung (`when:`) nicht erfüllt, übersprungen |
| `failed` (rot) | Fehler, der Lauf bricht für diese Maschine ab, die Meldung steht direkt darunter |

Am Ende steht die Zusammenfassung `PLAY RECAP … ok=20 changed=0 failed=0`. **`changed=0` beim zweiten Lauf ist der Beweis für Idempotenz.**

> **Merke – drei Schalter, die man immer braucht:**
> `--check` = Probelauf, ändert nichts. `--diff` = zeigt bei Dateien die geänderten Zeilen. `-K` = fragt das sudo-Passwort für `become`.

> **Typische Falle bei Handlern:** Ein Handler läuft erst am Ende eines **erfolgreichen** Plays. Bricht der Lauf vorher ab, ist die Datei schon geändert, der Handler aber nie gelaufen. Beim nächsten Lauf ist die Datei „ok“, und der Handler wird nie mehr ausgelöst. Unser Playbook setzt den sysctl-Wert deshalb **zustandsbasiert** (Ist-Wert lesen, bei Abweichung setzen) und lässt den Admin-Teil mit `force_handlers: true` laufen. Im Playbook ist das kommentiert, gemeinsam lesen.

---

## Hands-on 1 – Vorbereitung mit Ansible

> **Wozu?** Die Einrichtung von VM2 soll nicht mehr von Hand passieren, sondern reproduzierbar aus einer Datei. Wer das Playbook hat, kann den Scanner jederzeit identisch neu aufbauen.
> **Was passiert?** VM1 wird Steuerknoten: Ansible installieren, per SSH-Schlüssel ohne Passwort auf VM2 kommen, die Verbindung testen. Dann lesen wir das Playbook, machen einen Probelauf und führen den Admin-Teil aus. Zum Schluss prüfen wir auf VM2 mit den bekannten Befehlen, ob Ansible wirklich getan hat, was es meldet.
> **Erfolg erkennst du an:** `ansible greenbone -m ping` antwortet mit `pong`; der Admin-Teil endet mit `failed=0`; ein zweiter Lauf meldet `changed=0`.

### 1a – VM1 wird Steuerknoten

Auf **VM1** als `schulung`:

```bash
sudo dnf -y install ansible-core                   # RHEL 9: AppStream, Rocky/Alma: ebenfalls im Standard-Repo
ansible --version | head -1                        # ansible [core 2.14.x]

# Eigener SSH-Schlüssel für VM1 → VM2 (Prinzip wie Tag 1, Hands-on 2, diesmal Linux → Linux)
ssh-keygen -t ed25519 -N '' -f ~/.ssh/id_ed25519   # -N '': ohne Passphrase, damit Ansible ohne Nachfrage arbeiten kann (Labor!)
ssh-copy-id schulung@192.168.56.20                 # einmal das Passwort von schulung auf VM2
ssh schulung@192.168.56.20 hostname                # lab-podman, ohne Passwortabfrage

# Ist das Material aktuell? (Tag 2 per scp kopiert – bei Bedarf erneut vom Arbeitsplatz kopieren)
cd ~/material/ansible && ls -R                     # in den Ansible-Ordner wechseln und alle Dateien darin auflisten (-R: mit Unterordnern)
cat inventory.ini ansible.cfg                      # Inventar (WER wird verwaltet) und Einstellungen lesen
```

Erste Kontakte über das Inventar, noch ohne Playbook (**Ad-hoc-Befehle**):

```bash
ansible greenbone -m ping                          # lab-podman | SUCCESS => "ping": "pong"   (Python auf VM2 läuft)
ansible greenbone -a 'id'                          # Befehl auf VM2 als schulung
ansible greenbone -a 'id' -b -K                    # -b (become) = mit sudo → uid=0(root)
ansible greenbone -m setup -a 'filter=ansible_memtotal_mb'       # ein Fakt: RAM von VM2
ansible-inventory --graph                          # @greenbone: lab-podman
```

> `ping` ist kein ICMP-Ping: Ansible meldet sich per SSH an, startet Python und bekommt `pong` zurück. Scheitert es, liegt es fast immer an SSH (Schlüssel, Host-Key, Benutzer) – dann zuerst `ssh schulung@192.168.56.20` von Hand probieren.

### 1b – Das Playbook lesen: Welcher Handgriff ist welcher Task?

```bash
less ~/material/ansible/greenbone-podman.yml    # das Playbook lesen (q beendet less, / sucht)
less ~/material/ansible/templates/compose.tls-pq.yaml.j2  # die Vorlage für die TLS-Ergänzung lesen ({{ … }} = Variablen)
```

Gemeinsam durchgehen und zuordnen (die Handbefehle stehen weiter unten unter „Zum Nachschlagen“):

| Handgriff (bisher) | Task im Playbook | Modul |
|---|---|---|
| `dnf config-manager --add-repo …docker-ce.repo` | Paketquelle von Docker | `yum_repository` |
| `dnf install docker-compose-plugin`, `rpm -q docker-ce` | Compose-Plugin installieren / Docker-Engine darf NICHT installiert sein | `dnf` (`present` / `absent`) |
| `loginctl enable-linger schulung` | Linger | `command` mit `creates:` (läuft nur, wenn die Datei fehlt) |
| `echo … > /etc/sysctl.d/90-greenbone-rootless.conf`, `sysctl` | Benutzer dürfen Ports ab 443 öffnen | `copy` + `command` |
| `df -h /home`, `grep schulung /etc/subuid`, `nproc`, `free` | Freien Platz ermitteln / Genug Platz … ? / UID-Bereich | `command` + `assert` |
| `update-crypto-policies --set DEFAULT:PQ`, `systemctl restart sshd` | Kryptorichtlinie setzen + Handler „sshd neu starten“ | `command` + `systemd` |
| `systemctl --user enable --now podman.socket` | Podman-API-Socket des Benutzers | `systemd` mit `scope: user` |
| `mkdir ~/greenbone`, `curl -o compose.yaml …` | Arbeitsverzeichnis / Offizielle compose.yaml holen | `file`, `get_url` |
| `cp compose.tls-pq.yaml ~/greenbone/` | Ergänzung **aus den Variablen erzeugen** | `template` |
| Alias in `~/.bashrc` eintragen | Alias gb | `lineinfile` (genau eine Zeile, keine Dubletten) |
| `cp greenbone-compose.service …`, `systemctl --user enable` | Autostart-Dienst / Stack starten | `template`, `systemd` |

Die **Eigenschaften des Stacks** stehen als Variablen oben im Benutzer-Teil:

```yaml
gb_project: greenbone-community-edition        # Präfix aller Container und Volumes
gb_tls_protocols: "TLSv1.3"                    # → ssl_protocols in compose.tls-pq.yaml
gb_tls_groups: "X25519MLKEM768"                # → ssl_ecdh_curve in compose.tls-pq.yaml
gb_autostart: true                             # → systemctl --user enable greenbone-compose
gb_scanner2: false                             # → zweiter OpenVAS-Scanner (Tag 7, Hands-on 6)
```

Geändert wird **dort** (oder für einen Lauf mit `-e name=wert`), nicht in den Dateien auf VM2. Die erzeugten Dateien tragen deshalb oben den Hinweis `Ansible managed`.

**Aufgabe 1.1:** Finde im Playbook die beiden Stellen, an denen Ansible bewusst **nichts ändert**, sondern nur liest (`changed_when: false`). Warum ist das für die Idempotenz wichtig?

### 1c – Probelauf und Admin-Teil

```bash
cd ~/material/ansible                                                  # alle ansible-Befehle in diesem Ordner, sonst fehlen Inventar und ansible.cfg
ansible-playbook greenbone-podman.yml --syntax-check                   # nur prüfen, ob das YAML gültig ist – führt nichts aus
ansible-playbook greenbone-podman.yml -K --tags admin --check --diff   # Probelauf: was WÜRDE sich ändern?
ansible-playbook greenbone-podman.yml -K --tags admin                  # jetzt wirklich (fragt das sudo-Passwort von schulung auf VM2)
```

Erwartet beim ersten Lauf: mehrere `changed` (Paketquelle, Compose-Plugin, Linger, sysctl, Kryptorichtlinie, Handler „sshd neu starten“), am Ende `failed=0`. Die Prüfung meldet zum Beispiel `"msg": "71 GB frei unter /home, 4 vCPU, 11712 MB RAM"`. Ist zu wenig da, bricht `assert` hier ab, **bevor** Gigabytes an Images gezogen werden.

> Ansible hat gerade sshd auf VM2 neu gestartet, über eine SSH-Verbindung, die dabei bestehen bleibt. Bestehende Sitzungen überleben einen Neustart von sshd, nur neue Verbindungen nutzen die neue Kryptorichtlinie.

### 1d – Vertrauen ist gut, Kontrolle ist besser

Auf **VM2** als `schulung` prüfen, ob der Soll-Zustand wirklich da ist. Das sind genau die Kontrollbefehle, die man auch nach einer Einrichtung von Hand nimmt:

```bash
rpm -q docker-compose-plugin; rpm -q docker-ce      # Plugin ja, Engine "nicht installiert"
loginctl show-user schulung -p Linger               # Linger=yes
sysctl net.ipv4.ip_unprivileged_port_start          # 443
update-crypto-policies --show                       # DEFAULT:PQ
ssh -Q kex | grep mlkem                             # mlkem768x25519-sha256
podman compose version                              # >>>> Executing external compose provider "/usr/libexec/docker/cli-plugins/docker-compose" <<<<
```

> Ohne den sysctl-Wert bricht `up` später bei nginx ab mit „rootlessport cannot expose privileged port 443“. Die Einstellung erlaubt **allen** Benutzern Ports ab 443. Auf einer Laborkiste ist das in Ordnung, auf einem gemeinsam genutzten Server muss man es abwägen (Alternative: nginx auf 8443 umlegen, siehe Hands-on 6, dann `-e gb_https_port=8443` – der sysctl-Task wird übersprungen).

> **Ein-VM-Variante** (Tag 0, Abschnitt 5): Steuerknoten und verwalteter Knoten sind dieselbe Maschine. Im Inventar dann `lab-podman ansible_connection=local ansible_user=schulung` eintragen, SSH entfällt.

### Zum Nachschlagen: dieselben Schritte von Hand

Das Playbook tut genau das, was hier steht. Diese Befehle helfen beim Verstehen der Tasks und bei der Fehlersuche, wenn ein Task rot wird. Auf VM2 müssen sie **nicht** zusätzlich ausgeführt werden.

**Teil A – einmalig als Administrator (mit sudo).** Das erledigt in der Praxis der Admin der Maschine, danach braucht der Betrieb kein sudo mehr.

```bash
# 1. Compose-Plugin aus der Docker-Paketquelle (KEINE Docker-Engine!)
sudo dnf -y install dnf-plugins-core                # bringt "dnf config-manager" mit
sudo dnf config-manager --add-repo https://download.docker.com/linux/rhel/docker-ce.repo  # Docker-Paketquelle eintragen (nur für das Compose-Plugin)
sudo dnf -y install docker-compose-plugin           # nur das Compose-Plugin, keine Docker-Engine
rpm -q docker-ce || echo "gut so: keine Docker-Engine installiert"  # -q: ist das Paket installiert? Hier soll es fehlen

# 2. Benutzerdienste laufen auch ohne Anmeldung und nach dem Booten ("linger")
sudo loginctl enable-linger schulung                # Benutzerdienste von schulung laufen ab dem Booten, auch ohne Anmeldung
loginctl show-user schulung -p Linger               # Linger=yes

# 3. Benutzer dürfen Ports ab 443 öffnen (nginx im Greenbone-Stack lauscht auf 443)
echo 'net.ipv4.ip_unprivileged_port_start=443' | sudo tee /etc/sysctl.d/90-greenbone-rootless.conf  # Grenze für "privilegierte" Ports dauerhaft auf 443 senken
sudo sysctl --system >/dev/null                     # alle sysctl-Dateien sofort einlesen (Ausgabe verwerfen)
sysctl net.ipv4.ip_unprivileged_port_start          # 443

# 4. Platz im Home-Verzeichnis? (mind. 60 GB frei, Images + Feed landen dort)
df -h /home                                         # freier Platz auf /home (dort landen rootless Images und Volumes)
grep schulung /etc/subuid /etc/subgid               # UID-Bereich für den Benutzer vorhanden

# 5. Kryptorichtlinie mit Post-Quanten-Verfahren (siehe Theorie). Ohne sie können curl und
#    openssl auf der VM die streng eingestellte Greenbone-Oberfläche nicht mehr erreichen.
sudo update-crypto-policies --set DEFAULT:PQ       # systemweite Kryptorichtlinie umstellen (wirkt auf neu gestartete Programme)
update-crypto-policies --show                      # DEFAULT:PQ
sudo systemctl restart sshd                        # SSH bietet jetzt mlkem768x25519-sha256 an (Tag 1)
```

> Ohne Schritt 3 bricht `up` bei nginx ab mit „rootlessport cannot expose privileged port 443“. Die Einstellung erlaubt **allen** Benutzern Ports ab 443. Auf einer Laborkiste ist das in Ordnung, auf einem gemeinsam genutzten Server muss man es abwägen (Alternative: nginx auf 8443 umlegen, siehe Hands-on 6).

**Teil B – ab hier als Benutzer `schulung`, ohne sudo:**

```bash
# 6. Podman-API-Socket des Benutzers aktivieren
systemctl --user enable --now podman.socket          # Podman-API-Socket des Benutzers starten und beim Anmelden/Booten aktivieren
ls -l $XDG_RUNTIME_DIR/podman/podman.sock            # /run/user/1000/podman/podman.sock
curl -s --unix-socket $XDG_RUNTIME_DIR/podman/podman.sock http://d/_ping ; echo     # OK
podman info --format '{{.Host.Security.Rootless}} {{.Host.RootlessNetworkCmd}} {{.Store.GraphRoot}}'  # rootless? welches Netzwerkprogramm? wo liegen Images und Volumes?
#   true pasta /home/schulung/.local/share/containers/storage

# 7. Welcher Provider wird verwendet?
podman compose version                                                              # welcher Provider steckt hinter "podman compose"?
#   >>>> Executing external compose provider "/usr/libexec/docker/cli-plugins/docker-compose" <<<<
#   Docker Compose version v5.x

# 8. Ressourcen prüfen (mind. 4 CPU / 8 GB)
nproc ; free -h                                 # Anzahl CPU-Kerne; RAM in lesbaren Einheiten

# 9. Arbeitsverzeichnis im eigenen Home
mkdir -p ~/greenbone && cd ~/greenbone          # Arbeitsordner anlegen und hineinwechseln
curl -f -L -o compose.yaml https://greenbone.github.io/docs/latest/_static/compose.yaml  # offizielle Compose-Datei holen (-o: unter diesem Namen speichern)

# 10. Ergänzung: Oberfläche nur mit TLS 1.3 und Post-Quanten-Schlüsselaustausch
# (im Playbook: Task „Ergänzung compose.tls-pq.yaml aus den Variablen erzeugen“, Vorlage ~/material/ansible/templates/compose.tls-pq.yaml.j2)
less ~/greenbone/compose.tls-pq.yaml            # erzeugte Ergänzung lesen
```

Alias für diesen Tag (in `~/.bashrc`, trägt das Playbook ein), mit **beiden** Compose-Dateien:

```bash
alias gb='podman compose -p greenbone-community-edition -f ~/greenbone/compose.yaml -f ~/greenbone/compose.tls-pq.yaml'  # Kurzform mit Projektname und beiden Compose-Dateien
```

Von Hand ziehen und starten (im Playbook: Tasks „Images ziehen“ und „Stack starten“, der zweite über den Autostart-Dienst aus Hands-on 7):

```bash
gb pull                                         # alle Images holen (~9 GB)
gb up -d                                        # Stack im Hintergrund starten
```

### Was `compose.tls-pq.yaml` macht

Ansible erzeugt die Datei aus der Vorlage `templates/compose.tls-pq.yaml.j2` und setzt dabei `gb_tls_protocols` und `gb_tls_groups` ein. Die offizielle `compose.yaml` bleibt unverändert. Die zweite Datei ergänzt sie, Compose führt beide zusammen (wie die `compose.patch.yaml` beim Ziel an Tag 7):

```text
gvm-config  ──schreibt──►  nginx_config_vol: default.conf, headers.conf
nginx-tls-pq ──schreibt──► nginx_config_vol: tls-pq.conf      (startet nach gvm-config)
nginx        ──liest alle *.conf──► HTTPS auf 443 nur mit:
                                     ssl_protocols  TLSv1.3;
                                     ssl_ecdh_curve X25519MLKEM768;
```

- `ssl_protocols TLSv1.3` lehnt TLS 1.2 und älter ab.
- `ssl_ecdh_curve X25519MLKEM768` erlaubt als Schlüsselaustausch **nur** das hybride Verfahren. Ein Client, der nur klassisch (z. B. X25519) kann, bekommt einen Handshake-Fehler.
- Warum ein eigener Dienst und keine eingehängte Datei? Das Verzeichnis `/etc/nginx/conf.d` ist im nginx-Container ein schreibgeschütztes Volume, dort lässt sich keine zusätzliche Datei einhängen (Fehler „read-only file system“). Der kleine Dienst `nginx-tls-pq` legt die Datei deshalb vor dem Start von nginx direkt in das Volume. Das wiederholt er bei jedem `up`.
- Möglich macht das der nginx im Greenbone-Image: Er ist mit **OpenSSL 3.5** gebaut, das ML-KEM beherrscht (`gb exec nginx nginx -V 2>&1 | grep OpenSSL`).

> Die Hinweiszeile „Executing external compose provider …“ kann man in `~/.config/containers/containers.conf` unter `[engine]` mit `compose_warning_logs = false` abschalten.

> **Merke:** Ab jetzt **nie** `sudo podman` für Greenbone. Mit sudo landet man in der root-Welt, und dort gibt es diesen Stack nicht („Zwei Schränke“, Tag 5).

## Hands-on 2 – Benutzer-Teil: Images ziehen und Stack starten

> **Wozu?** Jetzt kommt der eigentliche Stack auf VM2, vollständig ohne sudo, und zwar mit genau den Eigenschaften, die im Playbook stehen.
> **Was passiert?** Der Benutzer-Teil des Playbooks aktiviert den Podman-Socket, legt `~/greenbone` mit beiden Compose-Dateien an, trägt den Alias `gb` ein, installiert den Autostart-Dienst, zieht fehlende Images (rund 9 GB) und startet den Stack über den Dienst. Währenddessen schauen wir auf VM2 zu, wie Images und Container entstehen.
> **Erfolg erkennst du an:** `PLAY RECAP … failed=0`, `podman ps` zeigt die Dienste aus der Tabelle unten, ein zweiter Lauf meldet `changed=0`.

**Erst ziehen, dann starten.** Die Feed-Images sind groß (Vulnerability-Tests ~3 GB, SCAP ~1,8 GB, gesamt rund 9 GB). Das Playbook zieht deshalb zuerst alle fehlenden Images und startet erst danach. Bricht ein Download ab, startet man das Playbook einfach erneut: Vorhandene Images werden übersprungen.

Auf **VM1**:

```bash
cd ~/material/ansible                                                   # Ansible-Ordner auf VM1
ansible-playbook greenbone-podman.yml --tags benutzer --check --diff    # Probelauf, ohne sudo (become: false)
ansible-playbook greenbone-podman.yml --tags benutzer                   # dauert beim ersten Mal (Downloads)
```

Gleichzeitig auf **VM2** (zweites Terminal, als `schulung`) zuschauen:

```bash
source ~/.bashrc; alias gb                         # der Alias, den Ansible eingetragen hat
watch -n5 "podman images --format '{{.Repository}} {{.Size}}' | sed 's#registry.community.greenbone.net/community/##'"
```

Wenn das Playbook fertig ist, auf **VM2**:

```bash
systemctl --user status greenbone-compose.service --no-pager     # active (exited) – hat "up -d" ausgeführt
podman images --format 'table {{.Repository}}\t{{.Tag}}\t{{.Size}}' | sed 's#registry.community.greenbone.net/community/##'
gb ps -a --format 'table {{.Service}}\t{{.Status}}'                                              # alle Dienste inkl. beendeter (-a), nur Name und Status
podman ps -a --format 'table {{.Names}}\t{{.Status}}' | sed 's/greenbone-community-edition-//'   # zeigt zusätzlich (healthy)
```

> `gb ps` zeigt unter Podman **keinen** Health-Status an (die Podman-API liefert ihn nicht im Docker-Format). Den sieht man mit `podman ps` oder `podman inspect <container> --format '{{.State.Health.Status}}'`.

**Erwartetes Ergebnis nach 1–2 Minuten (Ansicht `podman ps -a`):**

| Zustand | Dienste |
|---|---|
| `Up … (healthy)` | vulnerability-tests, notus-data, scap-data, cert-bund-data, dfn-cert-data, data-objects, report-formats, gsa |
| `Up` | redis-server, pg-gvm, gvmd, gsad, nginx, ospd-openvas, openvasd, openvas |
| `Exited (0)` (Einmal-Jobs, korrekt) | gpg-data, gvm-config, nginx-tls-pq, configure-openvas, pg-gvm-migrator, gvm-tools |

```bash
gb logs -f ospd-openvas    # "Loading VTs …"  →  "Finished loading VTs. The VT cache has been updated …"
gb logs -f gvmd            # danach: Übernahme von NVTs, SCAP- und CERT-Daten in PostgreSQL (dauert am längsten)
```

> **Healthchecks unter Podman** werden von **systemd-Timern** ausgeführt, je Container mit Healthcheck einer, benannt nach der Container-ID (rootless als Benutzer-Timer: `systemctl --user list-timers --all | grep -E '[0-9a-f]{64}'`). Ohne systemd (z. B. Podman in einem Container) bleiben Container auf „starting“ hängen und abhängige Dienste starten nie.

### Idempotenz und Konfigurationsdrift

Auf **VM1** das Playbook ein zweites Mal komplett laufen lassen:

```bash
ansible-playbook greenbone-podman.yml -K        # ganzes Playbook noch einmal (-K fragt das sudo-Passwort)
#   PLAY RECAP  lab-podman : ok=… changed=0 … failed=0     ← nichts zu tun, alles im Soll-Zustand
```

**Aufgabe 2.1 (Drift):** Ändere auf **VM2** von Hand in `~/greenbone/compose.tls-pq.yaml` die Zeile `ssl_ecdh_curve` (z. B. auf `X25519`). Führe auf VM1 `ansible-playbook greenbone-podman.yml --tags benutzer --check --diff` aus. Was zeigt der Diff? Lass das Playbook dann ohne `--check` laufen. Welche Tasks melden `changed`, und warum läuft der Handler „Stack aktualisieren“? Was lernst du daraus über Handänderungen an Maschinen, die Ansible verwaltet?

## Hands-on 3 – Fehlerbild „gvmd startet nicht“ (geführte Diagnose)

> **Wozu?** Ein echter Fehler, wie er im Betrieb vorkommt. Die Diagnose-Reihenfolge, die du hier übst, passt auf fast jeden Container, der nicht startet.
> **Was passiert?** Der Trainer startet den Stack absichtlich mit dem anderen Compose-Provider. gvmd stürzt ab, und du verfolgst die Spur von den Logs über den Benutzer im Image bis zu den Rechten am Volume und zur Restart-Policy. Danach zurück zum richtigen Provider.
> **Erfolg erkennst du an:** Du kannst die Ursache in zwei Sätzen erklären, und nach der Lösung läuft gvmd wieder (`Up`).

Ziel: Fehlersuche an einem echten Fall üben. Der Trainer baut den Fehler nach, indem er den Stack mit dem anderen Provider startet:

```bash
gb down                                               # Container weg, Volumes bleiben (noch)
sudo dnf -y install podman-compose                    # EPEL ist seit Tag 5 aktiv (Paket installieren braucht sudo)
podman volume rm greenbone-community-edition_gvmd_socket_vol  # Socket-Volume löschen, damit es frisch angelegt wird
cd ~/greenbone                                        # Ordner mit der compose.yaml
PODMAN_COMPOSE_PROVIDER=podman-compose podman compose -p greenbone-community-edition -f compose.yaml up -d  # Umgebungsvariable nur für diesen Befehl: anderen Provider erzwingen
#   … Error: unable to start container …: starting some containers: internal libpod error
```

Aufgabe für den TN mit den Werkzeugen der letzten Tage:

```bash
podman ps -a --format 'table {{.Names}}\t{{.Status}}' | grep -v 'Exited (0)'  # alle Container ohne die sauber beendeten Einmal-Jobs
#   …gvmd_1   Exited (1)   ← Problem! (Die Oberfläche lädt trotzdem, nur der Login scheitert.)
podman logs greenbone-community-edition_gvmd_1 | tail -5  # letzte 5 Logzeilen von gvmd (podman-compose benennt mit _1 statt -1)
#   CRITICAL … Could not write PID file at /run/gvmd/gvmd.pid
#   Starting gvmd failed
podman run --rm --entrypoint id registry.community.greenbone.net/community/gvmd:stable gvmd  # welcher Benutzer ist "gvmd" im Image? --entrypoint id ersetzt den Startbefehl
#   uid=1001(gvmd)
M=$(podman volume inspect greenbone-community-edition_gvmd_socket_vol --format '{{.Mountpoint}}')  # Pfad des Volumes auf dem Host in Variable M merken
podman unshare ls -lnd $M      # 0 0       ← im Container gehört das Verzeichnis root, gvmd (1001) darf nicht schreiben
ls -lnd $M                     # 1000 1000 ← auf dem Host ist "root im Container" der Benutzer schulung selbst
podman inspect greenbone-community-edition_gvmd_1 --format '{{.HostConfig.RestartPolicy.Name}}'  # Restart-Policy des Containers abfragen
#   no                         ← deploy.restart_policy wurde nicht übernommen, daher kein Neustart
```

**Ursachen:**

1. Ein Volume übernimmt Besitzer und Rechte vom **ersten** Container, der es einhängt. podman-compose startet die Container hier in einem Pod fast gleichzeitig, dadurch hängt ein anderer Dienst `gvmd_socket_vol` zuerst ein und das Volume gehört root (im Container).
2. podman-compose übernimmt `deploy.restart_policy` nicht. `gvmd` wird also nach dem Fehler nicht neu gestartet.

**Lösung:** zurück zum empfohlenen Provider, mit frischem Volume:

```bash
PODMAN_COMPOSE_PROVIDER=podman-compose podman compose -p greenbone-community-edition -f compose.yaml down  # Stack des falschen Providers abbauen
podman pod rm -f pod_greenbone-community-edition 2>/dev/null  # podman-compose legt einen Pod an – auch den entfernen (Fehlermeldung verwerfen)
podman volume rm greenbone-community-edition_gvmd_socket_vol  # Volume mit falschen Rechten löschen
gb up -d                                     # wieder mit docker-compose
gb ps --format 'table {{.Service}}\t{{.Status}}' | grep gvmd                                                             # läuft gvmd jetzt?
podman unshare ls -lnd $(podman volume inspect greenbone-community-edition_gvmd_socket_vol --format '{{.Mountpoint}}')   # 1001 1001
sudo dnf -y remove podman-compose            # damit nicht versehentlich der falsche Provider greift
```

> Lehre: **Logs → Benutzer im Image → Rechte am Volume → Restart-Policy.** Diese Reihenfolge funktioniert bei fast allen „Container startet nicht“-Fehlern.

*(Falls die Zeit knapp ist: Hands-on 3 nur am Whiteboard besprechen und die Diagnosebefehle am laufenden, gesunden Stack zeigen.)*

## Hands-on 4 – Überblick behalten

> **Wozu?** Rootless liegt alles unter `/home/schulung`, und Greenbone braucht viel RAM und Platz. Wer den Verbrauch kennt, plant VMs richtig und bemerkt Probleme früh.
> **Was passiert?** Container, Volumes, Ressourcen und Plattenplatz des Stacks auflisten, in Cockpit ansehen und Shells in drei verschiedenen Containern öffnen.
> **Erfolg erkennst du an:** Du kannst die drei größten RAM-Verbraucher nennen und weißt, wie viel Platz Images und Volumes belegen.

```bash
bash ~/material/scripts/container-uebersicht.sh greenbone  # Überblick, nur Greenbone
podman ps --format 'table {{.Names}}\t{{.Status}}' --filter label=com.docker.compose.project=greenbone-community-edition  # laufende Container des Projekts mit Status
podman ps -a --filter status=exited --format '{{.Names}} {{.Status}}'  # alle beendeten Container mit Exit-Code
podman stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}' | sort -k3 -h | tail -8  # RAM-Verbrauch sortiert, nur die 8 größten
podman volume ls --filter name=greenbone      # Volumes des Stacks
podman system df                              # Images ~9 GB, Volumes ~25 GB – alles unter /home/schulung
```

**Cockpit** (`https://192.168.56.20:9090` → *Podman containers*): Als `schulung` anmelden. Die Greenbone-Container erscheinen als **Benutzer-Container**, mit Logs und einer Konsole für jeden Container.

**Aufgabe 4.1:** Welche drei Container brauchen am meisten RAM? (Typisch: redis-server mit den VTs, gvmd/pg-gvm während der Feed-Übernahme, ospd-openvas.) Was folgt daraus für die VM-Größe?

**Aufgabe 4.2:** Öffne eine Shell
- im `gvmd`-Container als Benutzer `gvmd` und zeige `gvmd --version`
- im `pg-gvm`-Container als Benutzer `postgres` und liste die Datenbanken (`psql -l`)
- im `redis-server`-Container: Gibt es eine Shell? Welche?

## Theorie – Wie die Greenbone-Container miteinander reden (25 min)

Der Stack besteht aus rund 20 Containern. Jeder macht genau eine Sache, und erst zusammen ergeben sie einen Schwachstellenscanner. Dabei nutzen sie **drei verschiedene Wege**, miteinander zu reden:

| Weg | Bild | Wie es technisch funktioniert | Wer nutzt ihn? |
|---|---|---|---|
| **Unix-Socket** in einem gemeinsamen Volume | **Briefkasten** | Ein Dienst legt eine Socket-Datei an (`ls -l` zeigt ein `s` vorne). Das Volume ist in zwei Containern eingehängt, beide sehen **dieselbe Datei**. Wer schreiben darf, kann über diese Datei mit dem Dienst sprechen, ganz ohne IP-Adresse und Port. | gsad → gvmd, gvmd → PostgreSQL, gvmd → ospd-openvas, openvas → redis |
| **Netz** mit DNS-Namen | **Telefon** | Alle Container hängen im Compose-Netz `greenbone-community-edition_default` (10.89.0.0/24). Der eingebaute DNS-Dienst (Podman: `aardvark-dns`, Docker: `127.0.0.11`) übersetzt Servicenamen wie `gsad` in die aktuelle IP. | nginx → gsad (HTTP, Port 9392), openvas → openvasd (HTTP, Port 80) |
| **Gemeinsames Volume** mit Dateien | **Schwarzes Brett** | Ein Container schreibt Dateien in ein Volume, ein anderer liest sie. Keine Verbindung, kein Protokoll, nur Dateien. | Feed-Container → gvmd und ospd-openvas, gsa → nginx |

Dazu kommen **zwei Wege nach draußen**: der Browser **herein** zu nginx (`rootlessport` lauscht auf `127.0.0.1:443`, erreichbar per SSH-Tunnel) und der Scanner **hinaus** zum Ziel (über **pasta**, das Ziel sieht die IP von VM2).

### Das Gesamtbild

```text
  Laptop: Browser https://127.0.0.1:8443
        │  SSH-Tunnel (Tag 4)
════════╪═══════════════════════  VM2 lab-podman  ══════════════════════════════════════════
        ▼  127.0.0.1:443 ──rootlessport──►
   ┌─────────┐        Dateien      ┌─────┐
   │  nginx  │◄─── gsa_data_vol ───│ gsa │   (bringt die Web-Oberfläche als HTML/JS-Dateien mit)
   └────┬────┘                     └─────┘
        │ ☎ HTTP  gsad:9392
        ▼
   ┌─────────┐
   │  gsad   │   übersetzt Klicks im Browser in GMP-Befehle
   └────┬────┘
        │ ✉ GMP (XML)   /run/gvmd/gvmd.sock                     (Volume gvmd_socket_vol)
        ▼
   ┌─────────┐  ✉ SQL  /var/run/postgresql   ┌────────┐
   │  gvmd   │──────────────────────────────►│ pg-gvm │  Aufgaben, Ziele, Berichte
   └────┬────┘        (psql_socket_vol)      └────────┘
        │ ▲ Dateien: scap_data_vol, cert_data_vol, data_objects_vol ◄── Feed-Container
        │ ✉ OSP (XML)   /run/ospd/ospd-openvas.sock             (Volume ospd_openvas_socket_vol)
        ▼
   ┌────────────────────────────────┐  ✉ /run/redis/redis.sock  ┌──────────────┐
   │ ospd-openvas                   │──────────────────────────►│ redis-server │
   │   └─ startet den Prozess       │      (redis_socket_vol)   └──────────────┘
   │      openvas = der Scanner     │
   └───┬──────────────────────┬─────┘
       │ ▲ Dateien: vt_data_vol (NVTs) ◄── vulnerability-tests
       │                      │ ☎ HTTP  openvasd:80   ┌──────────┐
       │                      └──────────────────────►│ openvasd │◄── notus_data_vol ◄── notus-data
       │                                              └──────────┘
       │ Pakete an 192.168.56.10 ──pasta──►
═══════╪════════════════════════════════════════════════════════════════════════════════════
       ▼
  VM1 lab-docker: sieht als Absender 192.168.56.20
```

### Ein Scan von Anfang bis Ende

1. Du klickst in der Oberfläche auf **Start**. Der Browser schickt eine HTTPS-Anfrage durch den SSH-Tunnel an `127.0.0.1:443` auf VM2. Dort lauscht der Benutzerprozess **rootlessport** und reicht die Verbindung in den Netz-Namespace des Benutzers an den nginx-Container weiter.
2. **nginx** liefert die Oberfläche selbst als Dateien aus (aus `gsa_data_vol`). Alles unter `/gmp`, `/login` und `/logout` reicht nginx per HTTP an **`gsad:9392`** weiter. Den Namen `gsad` löst der DNS-Dienst des Compose-Netzes auf.
3. **gsad** übersetzt die Anfrage in einen GMP-Befehl, hier `<start_task task_id="…"/>`, und schreibt ihn in den Socket **`/run/gvmd/gvmd.sock`**.
4. **gvmd** ist das Gehirn. Er liest Aufgabe, Ziel und Portliste aus **PostgreSQL** (über den Socket in `/var/run/postgresql`) und schickt per **OSP** den Befehl `<start_scan>` an **`/run/ospd/ospd-openvas.sock`**.
5. **ospd-openvas** startet im **selben Container** den Prozess **`openvas`**, den eigentlichen Scanner. openvas liest die Prüfroutinen (NVTs) als Dateien aus `vt_data_vol` und führt seine Arbeitsdaten („Wissensbasis“) in **redis** über `/run/redis/redis.sock`.
6. openvas schickt Pakete an das Ziel. Sie verlassen den Container über die Bridge im Netz-Namespace des Benutzers und gehen über **pasta** hinaus: pasta baut die Verbindung als normaler Prozess von VM2 aus auf, das Ziel sieht deshalb die IP von VM2 und nie die Container-IP. Darum braucht ospd-openvas die Rechte `NET_RAW` und `NET_ADMIN` (siehe `compose.yaml`).
7. Für Prüfungen anhand installierter Paketversionen (Notus, nur bei Scans mit Anmeldedaten) fragt openvas per HTTP **`openvasd:80`**.
8. Die Ergebnisse landen in redis. ospd-openvas sammelt sie ein, gvmd fragt regelmäßig per OSP nach (`<get_scans>`) und speichert sie in PostgreSQL.
9. Öffnest du den Bericht, läuft der Weg rückwärts: Browser → nginx → gsad → gvmd → PostgreSQL.

### Warum so viele Sockets und so wenige Ports?

- **Kein Port, keine Angriffsfläche:** Ein Unix-Socket ist nur im Dateisystem sichtbar. Von außen und aus dem Compose-Netz kommt niemand heran, der das Volume nicht eingehängt hat.
- **Dateirechte sind die Zugangskontrolle:** Wer den Socket öffnen darf, regeln Besitzer und Rechte der Datei. Das ist dieselbe Logik wie bei `chmod` an Tag 1.
- **Schnell:** Kein TCP, keine Prüfsummen, keine Umwege über die Bridge.
- **Nachteil:** Alle beteiligten Container müssen **auf demselben Host** laufen und das **Volume mit passenden Rechten** teilen. Genau das ging in Hands-on 3 schief: `gvmd_socket_vol` gehörte `root`, gvmd läuft als Benutzer `gvmd` (UID 1001) und konnte dort weder PID-Datei noch Socket anlegen.

**Merke:** In den Containern stehen unterschiedliche Benutzernamen vor derselben Datei (in gvmd `gvmd`, in ospd-openvas `ospd-openvas`). Für den Kernel zählt nur die **Nummer** (UID 1001). Namen kommen aus der `/etc/passwd` des jeweiligen Images. Rootless kommt eine zweite Übersetzung dazu: UID 1001 im Container ist auf dem Host UID **101000** (Bereich ab 100000 aus `/etc/subuid`, UID 0 im Container = `schulung` selbst).

---

## Hands-on 4b – Die Verbindungen nachweisen

> **Wozu?** Die Theorie vom Vormittag am lebenden Stack belegen: Welche Container reden über Sockets, welche übers Netz, welche über gemeinsame Dateien?
> **Was passiert?** Nur lesend: Socket-Dateien in den Volumes finden, die Namensauflösung im Compose-Netz prüfen, den Scanner-Eintrag in gvmd und die Daten in PostgreSQL und Redis abfragen.
> **Erfolg erkennst du an:** Du kannst für jeden der drei Wege ein Beispiel am Bildschirm zeigen.

Alles hier ist nur Lesen, am Stack ändert sich nichts. `gb` ist der Alias aus Hands-on 1.

**1. Die Briefkästen: vier Socket-Volumes**

```bash
podman volume ls --filter name=socket                # die vier Socket-Volumes (Briefkästen)
gb exec -T gvmd ls -l /run/gvmd /run/ospd            # srw-rw-rw- … gvmd.sock, ospd-openvas.sock
gb exec -T gvmd ls -la /var/run/postgresql | grep PGSQL   # .s.PGSQL.5432 = Socket von PostgreSQL
gb exec -T ospd-openvas ls -l /run/redis              # redis.sock
```

Dieselbe Datei in zwei Containern: Die Inode-Nummer (erste Spalte) ist gleich, die Benutzernamen sind verschieden, die UID ist gleich.

```bash
gb exec -T gvmd         ls -li /run/ospd/ospd-openvas.sock   # dieselbe Socket-Datei aus Sicht von gvmd: -i zeigt die Inode-Nummer
gb exec -T ospd-openvas ls -li /run/ospd/ospd-openvas.sock   # … und aus Sicht von ospd-openvas: gleiche Inode = gleiche Datei
gb exec -T ospd-openvas ls -ln /run/ospd/ospd-openvas.sock   # -n: Nummern statt Namen
M=$(podman volume inspect greenbone-community-edition_ospd_openvas_socket_vol --format '{{.Mountpoint}}')  # Pfad des Socket-Volumes auf dem Host
ls -lnd $M                    # 101000 101000 – so sieht der Host die UID 1001
podman unshare ls -lnd $M     # 1001 1001     – Blick durch die Brille des Benutzer-Namespace
podman unshare cat /proc/self/uid_map           # UID-Übersetzung des Benutzer-Namespace (Container-UID → Host-UID)
```

**2. Wer spricht mit welchem Socket?**

```bash
gb exec -T -u gvmd gvmd gvmd --get-scanners 2>/dev/null               # Scanner, die gvmd kennt, mit Socket-Pfad
#   08b69003-…  OpenVAS  /run/ospd/ospd-openvas.sock  0  OpenVAS Default   ← so findet gvmd den Scanner
gb exec -T -u gvmd gvmd psql -d gvmd -Atc 'select count(*) from nvts;'  # -A: nur Werte, -t: ohne Kopfzeilen, -c: diese eine SQL-Abfrage
#   Anzahl der NVTs, die gvmd kennt. psql spricht über den Socket mit dem Container pg-gvm.
gb exec -T redis-server redis-cli -s /run/redis/redis.sock ping       # PONG
gb exec -T redis-server redis-cli -s /run/redis/redis.sock info keyspace  # Datenbanken in redis mit Anzahl der Schlüssel
#   db1, db2 … mit hunderttausenden Schlüsseln: die geladenen VTs. Darum braucht redis so viel RAM.
```

**3. Die Telefonleitungen: Netz und DNS**

```bash
gb exec -T nginx grep -A2 '^upstream' /etc/nginx/conf.d/default.conf   # server gsad:9392;
gb exec -T nginx getent hosts gsad                    # 10.89.0.x  gsad.dns.podman
gb exec -T nginx grep nameserver /etc/resolv.conf     # Gateway des Netzes = aardvark-dns
gb exec -T ospd-openvas cat /etc/openvas/openvas.conf # openvasd_server = http://openvasd:80
gb exec -T ospd-openvas bash -c 'timeout 3 bash -c "</dev/tcp/openvasd/80" && echo "openvasd:80 erreichbar"'  # ist openvasd über das Netz (DNS-Name + Port 80) erreichbar?
```

**4. Nur eine Haustür**

```bash
podman ps --format '{{.Names}}\t{{.Ports}}' | grep -- '->'  # nur Container mit veröffentlichten Ports (-> in der Spalte)
#   …-nginx-1   127.0.0.1:443->443/tcp, 127.0.0.1:9392->9392/tcp     ← nur nginx ist veröffentlicht
```

**Aufgabe 4b.1:** Zeichne das Gesamtbild aus dem Gedächtnis auf ein Blatt: alle Container mit Pfeilen, an jedem Pfeil Briefkasten ✉, Telefon ☎ oder Brett (Dateien). Vergleiche danach mit der Vorlage.

**Aufgabe 4b.2 (Gedankenexperiment, nicht ausführen):** Was fällt aus, wenn jeweils **einer** dieser Container steht: `nginx`, `gsad`, `gvmd`, `pg-gvm`, `ospd-openvas`, `redis-server`? Laufen bereits gestartete Scans weiter?

**Aufgabe 4b.3:** Warum kann man gvmd und ospd-openvas in dieser Compose-Datei **nicht** auf zwei verschiedene VMs verteilen, ohne etwas umzubauen?

## Hands-on 5 – Netzwerk unter rootless Podman

> **Wozu?** Rootless funktioniert das Netz anders als bei Docker an Tag 4. Das beeinflusst, was firewalld sieht und welche Absender-IP das Scan-Ziel bekommt.
> **Was passiert?** In den Netz-Namespace des Benutzers hineinschauen, die Rolle von pasta und rootlessport sehen, firewalld mit einem rootless veröffentlichten Port testen und prüfen, ob der Scanner das Ziel auf VM1 erreicht.
> **Erfolg erkennst du an:** Du kannst erklären, warum das Ziel die IP von VM2 sieht und warum ein rootless veröffentlichter Port erst nach der firewalld-Freigabe erreichbar ist.

Rootless darf Podman im Host weder Bridges anlegen noch NAT-Regeln schreiben. Deshalb baut es dem Benutzer einen **eigenen Netz-Namespace** („rootless-netns“). Darin liegen Bridge, veth-Paare, NAT-Regeln und der DNS-Dienst, genau wie bei rootful. Nach außen verbindet **pasta** diesen Namespace mit dem Host, veröffentlichte Ports nimmt **rootlessport** auf dem Host an.

```text
 Host VM2 (eth0, eth1 192.168.56.20)
   ├── rootlessport  lauscht auf 127.0.0.1:443 / 9392 ──┐
   └── pasta  (Benutzerprozess, öffnet Verbindungen     │
       │       nach draußen als normaler Prozess)       │
 ┌─────┴────── Netz-Namespace des Benutzers ────────────┴──────┐
 │  Bridge podman1 10.89.0.1  ── NAT-Regeln (netavark)          │
 │   ├─ veth ─ nginx 10.89.0.x     aardvark-dns auf 10.89.0.1   │
 │   ├─ veth ─ gsad, gvmd, pg-gvm, redis …                     │
 │   └─ veth ─ ospd-openvas (Scanner)                           │
 └──────────────────────────────────────────────────────────────┘
```

```bash
podman network ls                                     # Netze des Benutzers
podman network inspect greenbone-community-edition_default | jq '.[0] | {name, driver, subnets, dns_enabled}'  # Netz als JSON, jq zieht nur Name, Treiber, Subnetz und DNS heraus
ip -br addr | grep -E 'podman|veth' ; echo "(leer: im Host gibt es keine Bridge)"  # Bridges im Host suchen, danach Hinweis ausgeben
podman unshare --rootless-netns ip -br addr | head    # hier sind Bridge und veth-Enden
podman unshare --rootless-netns nft list ruleset | grep -E 'dnat|masquerade' | head  # NAT-Regeln im Netz-Namespace des Benutzers
#   ip daddr 127.0.0.1 tcp dport 443 … dnat to 10.89.0.x:443     ← nginx-Container
#   … masquerade                                                   ← ausgehend
sudo nft list ruleset | grep -ci netavark             # 0 – im Host selbst keine einzige Podman-Regel (nur Nachweis, sudo zum Lesen)
ps -eo comm,args | grep -E '^(pasta|rootlessport|aardvark)' | cut -c1-100  # die Hilfsprozesse von rootless Podman mit Aufruf (auf 100 Zeichen gekürzt)
ss -tlnp | grep -E ':443|:9392'                       # users:(("rootlessport",…))
```

Vergleich mit Tag 4 (Docker) und rootful Podman:

| | Docker (VM1) | Podman rootful | Podman rootless (VM2) |
|---|---|---|---|
| Bridge und NAT-Regeln | im Host, von `dockerd` | im Host, von `netavark` | im **Netz-Namespace des Benutzers**, von `netavark` |
| DNS im Netz | `127.0.0.11` | `aardvark-dns` (Gateway-IP) | `aardvark-dns` (Gateway-IP, z. B. `10.89.0.1`) |
| Weg nach draußen | MASQUERADE im Host | MASQUERADE im Host | **pasta** (Benutzerprozess) |
| Veröffentlichte Ports | DNAT im Host | DNAT im Host | Prozess `rootlessport` bzw. `pasta` lauscht |
| firewalld | wird **umgangen** | wird **umgangen** | **gilt** |
| Ports < 1024 | ja | ja | nur mit `ip_unprivileged_port_start` |
| Absender-IP beim Ziel | IP der VM | IP der VM | IP der VM |

**Aufgabe 5.1 – firewalld und rootless Podman:** Gibt es die Docker-Falle aus Tag 4 auch hier? Starte testweise einen Container mit offenem Port und teste von VM1 aus:

```bash
podman run -d --name fwtest -p 8099:80 docker.io/library/nginx:1.27-alpine  # Testcontainer mit veröffentlichtem Port 8099
ss -tlnp | grep 8099                       # lauscht: der Prozess pasta, kein DNAT
sudo firewall-cmd --list-ports             # 8099 nicht freigegeben
# auf VM1:  curl -s -m3 -o /dev/null -w '%{http_code}\n' http://192.168.56.20:8099   → ?
sudo firewall-cmd --add-port=8099/tcp      # nur zur Laufzeit freigeben
# auf VM1:  noch einmal                                                              → ?
sudo firewall-cmd --remove-port=8099/tcp   # Freigabe wieder entfernen
podman rm -f fwtest                        # Testcontainer löschen
```

Ergebnis notieren und mit Tag 4 vergleichen. Kernaussage: **Nie annehmen, sondern testen**, ob ein veröffentlichter Port von außen erreichbar ist.

### Erreicht der Scanner das Ziel?

```bash
SCANNER=$(podman ps --filter name=ospd-openvas --format '{{.Names}}')  # Namen des Scanner-Containers merken
podman exec -it $SCANNER bash                   # Shell im Scanner-Container
  timeout 3 bash -c '</dev/tcp/192.168.56.10/8080' && echo "Web offen"  # /dev/tcp: bash-eigener TCP-Verbindungstest, timeout bricht nach 3 s ab
  timeout 3 bash -c '</dev/tcp/192.168.56.10/6379' && echo "Redis offen"  # Redis-Port des Ziels
  timeout 3 bash -c '</dev/tcp/192.168.56.10/22'   && echo "SSH offen"  # SSH-Port des Ziels
  exit                                          # zurück auf VM2
```

Mitschnitt auf **VM1** während des Tests: Welche Absender-IP sieht das Ziel?

```bash
# VM1:
sudo tcpdump -ni any 'tcp port 8080 and tcp[tcpflags] & tcp-syn != 0'  # nur SYN-Pakete (Verbindungsaufbau) an Port 8080 mitschneiden
#   192.168.56.20.xxxxx > 192.168.56.10.8080   ← die IP von VM2, nicht die Container-IP 10.89.0.x
```

### Grenzen des Scanners im rootless-Betrieb

Der Scanner baut für Alive-Tests und Portscans eigene Pakete über **Raw-Sockets** (darum `NET_RAW`/`NET_ADMIN` in `compose.yaml`). Rootless gehen diese Pakete nicht unverändert ins Labornetz: pasta nimmt sie entgegen und baut daraus normale Verbindungen bzw. Pings des Benutzers. Im Labor gemessen, aus dem Container `ospd-openvas` gegen VM1:

| Probe über Raw-Socket | Antwort rootless | Bewertung |
|---|---|---|
| ICMP-Echo an 192.168.56.10 | Echo-Reply | korrekt |
| SYN an offenen Port (8080) | SYN-ACK | korrekt |
| SYN an geschlossenen Port (8081) | RST | korrekt |
| ICMP-Echo an nicht vergebene IP (192.168.56.99) | keine Antwort | korrekt |
| SYN an **nicht vergebene IP** (192.168.56.99) | **RST** | **falsch**: pasta meldet „Port zu“, obwohl es den Host gar nicht gibt |

**Folge für die Praxis:**

- Für **ein bekanntes Ziel** (unser Labor: 192.168.56.10) sind die Ergebnisse brauchbar: offene und geschlossene Ports stimmen.
- Beim Scan **ganzer Netzbereiche** würde ein Alive-Test über TCP Hosts als „lebend“ melden, die es nicht gibt. Deshalb als Alive-Test **„ICMP Ping“** wählen (Tag 7) und Bereiche nicht mit TCP-Alive-Tests scannen.
- Wer ganze Netze professionell scannt, betreibt den Scanner rootful oder auf einer eigenen Maschine. Rootless ist der sichere Weg für Labor, Einzelziele und Lernumgebungen.

## Hands-on 6 – Zugriff, Passwort, Feed-Status

> **Wozu?** Der Scanner soll vom Arbeitsplatz bedienbar sein, aber nur über einen sicheren Weg und nur mit TLS 1.3 und Post-Quanten-Schlüsselaustausch.
> **Was passiert?** Admin-Passwort setzen, Oberfläche per SSH-Tunnel öffnen, mit `openssl` nachweisen, dass nur TLS 1.3 und `X25519MLKEM768` angenommen werden, den Rückfall per Playbook-Variable ausprobieren und den Feed-Status prüfen.
> **Erfolg erkennst du an:** Login im Browser klappt, `openssl s_client` zeigt `X25519MLKEM768`, TLS 1.2 wird abgelehnt, alle Feeds stehen auf „Current“.

```bash
gb exec -u gvmd gvmd gvmd --user=admin --new-password='Labor-Greenbone-2026!'  # Admin-Passwort setzen (im Container gvmd als Benutzer gvmd)
gb exec -u gvmd gvmd gvmd --get-users                   # Benutzer anzeigen
curl -sI http://127.0.0.1:9392/ | grep -i location      # → https://127.0.0.1:443/
curl -skI https://127.0.0.1/ | head -1                   # HTTP/1.1 200 OK
```

Vom Arbeitsplatz:

```powershell
ssh -L 8443:127.0.0.1:443 schulung@192.168.56.20  # Tunnel: Arbeitsplatz-Port 8443 → VM2 127.0.0.1:443
```

Browser: **https://127.0.0.1:8443** → Zertifikatswarnung bestätigen → `admin` / Passwort.

### Kontrolle: TLS 1.3 und Post-Quanten-Schlüsselaustausch

Auf **VM2** (Kryptorichtlinie `DEFAULT:PQ` aus Hands-on 1):

```bash
gb exec -T nginx nginx -T 2>/dev/null | grep -E 'ssl_protocols|ssl_ecdh_curve'  # nginx -T: komplette geladene Konfiguration ausgeben, nur die TLS-Zeilen
#   ssl_protocols TLSv1.3;
#   ssl_ecdh_curve X25519MLKEM768;
openssl s_client -connect 127.0.0.1:443 </dev/null 2>&1 | grep -E 'Protocol version|Negotiated TLS1.3 group'  # TLS-Verbindung aufbauen (</dev/null beendet sie sofort) und Protokoll/Gruppe zeigen
#   Negotiated TLS1.3 group: X25519MLKEM768          ← hybrid, quantensicherer Schlüsselaustausch
openssl s_client -connect 127.0.0.1:443 -tls1_2 </dev/null 2>&1 | grep -o 'alert protocol version'  # nur TLS 1.2 anbieten – muss scheitern
#   alert protocol version                            ← TLS 1.2 abgelehnt
openssl s_client -connect 127.0.0.1:443 -groups X25519 </dev/null 2>&1 | grep -o 'alert handshake failure'  # nur klassischen Schlüsselaustausch anbieten – muss scheitern
#   alert handshake failure                           ← rein klassischer Austausch abgelehnt
```

Im **Browser** am Arbeitsplatz: Entwicklertools (`F12`) → Reiter *Security* bzw. *Privacy and security* (Chrome/Edge) zeigt unter *Connection* das Protokoll `TLS 1.3` und den Schlüsselaustausch `X25519MLKEM768`. Lädt die Seite gar nicht („ERR_SSL_VERSION_OR_CIPHER_MISMATCH“ o. ä.), ist der Browser zu alt.

> **Getestet (Dez. 2026)** auf VM2 über den SSH-Tunnel: Chromium 143 und Firefox 144 laden die Oberfläche (Chromium meldet `TLS 1.3`, `X25519MLKEM768`), Login funktioniert. Ohne ML-KEM scheitern dagegen ein `curl` mit OpenSSL 3.0 (z. B. Debian 12) und die WebKit-Engine unter Linux mit einem Handshake-Fehler. Genau das ist gewollt, und genau das muss man vor dem strengen Schalten in der Produktion prüfen. Auch Werkzeuge wie `curl` unter Windows oder ältere Skripte und Monitoring-Agenten gehören auf diese Liste.

> **Falle:** Steht die Kryptorichtlinie der VM noch auf `DEFAULT`, scheitern `curl` und `openssl` auf der VM mit „handshake failure“, die Oberfläche wirkt kaputt. `update-crypto-policies --show` prüfen. Getestet auf Rocky Linux 9.9: mit `DEFAULT` schlägt `curl` fehl, mit `DEFAULT:PQ` antwortet die Oberfläche mit 200.

**Aufgabe 6.1:** Erlaube übergangsweise den klassischen Rückfall, und zwar **über das Playbook**, nicht von Hand auf VM2. Auf VM1:

```bash
ansible-playbook greenbone-podman.yml --tags benutzer --diff -e gb_tls_groups=X25519MLKEM768:X25519  # Variable nur für diesen Lauf überschreiben, --diff zeigt die Änderung
#   --- before … ssl_ecdh_curve X25519MLKEM768;   +++ after … ssl_ecdh_curve X25519MLKEM768:X25519;
#   RUNNING HANDLER [Stack aktualisieren]   ← podman compose up -d --remove-orphans, nginx-tls-pq und nginx werden neu erzeugt
```

Dann auf VM2 prüfen: Was handelt ein moderner Client aus, was ein Client mit `-groups X25519`? Tipp: Ein klassischer Austausch erscheint in der `openssl`-Ausgabe nicht als „Negotiated TLS1.3 group“, sondern als `Peer Temp Key: X25519`. Danach wieder streng stellen: das Playbook **ohne** `-e` laufen lassen, die Variable im Playbook gilt wieder. Diskutieren: Wann ist der Rückfall in der Produktion sinnvoll, wann nicht? Und: Soll eine dauerhafte Änderung per `-e` passieren oder als Änderung der Variable im Playbook (mit Git-Commit)?

**Feed-Status prüfen:** *Administration → Feed Status*. Alle vier Feeds (NVT, SCAP, CERT, GVMD_DATA) müssen den Status **Current** haben. Kontrolle auf der Kommandozeile:

```bash
gb logs ospd-openvas | grep -E 'Finished loading VTs'  # hat der Scanner die VTs fertig geladen?
gb logs gvmd | grep -iE 'update_nvt_cache|Updating|finished' | tail -10  # letzte Feed-Meldungen von gvmd
```

Erst wenn alles „Current“ ist, sind unter *Configuration → Scan Configs* „Full and fast“ & Co. mit Tausenden NVTs gefüllt und unter *Port Lists* die Standardlisten vorhanden.

**Option (nur Labor!):** Oberfläche direkt im Labornetz statt per Tunnel. In `~/greenbone/compose.override.yaml`:

```yaml
services:
  nginx:
    ports: !override
      - 192.168.56.20:443:443
```

`gb` muss dann zusätzlich `-f ~/greenbone/compose.override.yaml` bekommen. Danach `gb up -d nginx`. Rootless reicht das nicht: firewalld gilt, also zusätzlich `sudo firewall-cmd --add-service=https`. Diskutieren: Warum ist der Tunnel die bessere Lösung?

> **Ohne die sysctl-Einstellung aus Hands-on 1:** Mit `ports: !override` und `- 127.0.0.1:8443:443` lauscht nginx auf 8443, dafür braucht es keine Admin-Änderung. Der Tunnel lautet dann `ssh -L 8443:127.0.0.1:8443 …`.

## Hands-on 7 – Autostart, Neustarttest, Sicherung

> **Wozu?** Ein Scanner, der nach einem Stromausfall oder Patch-Neustart nicht von selbst wiederkommt, ist im Betrieb wertlos. Außerdem brauchen wir eine Sicherung der Datenbank mit Zielen, Aufgaben und Berichten.
> **Was passiert?** Wir prüfen den Autostart-Dienst, den das Playbook angelegt hat, starten VM2 neu und schauen, ob der Stack ohne Anmeldung wieder hochkommt. Danach sichern wir die Datenbank mit `pg_dump` aus dem Container heraus.
> **Erfolg erkennst du an:** Nach dem Reboot sind alle Container `Up`, `curl -skI https://127.0.0.1/` liefert `200`, und die Dump-Datei liegt in `~`.

Podman hat keinen Daemon, der nach einem Reboot Container wieder startet. Rootless übernimmt das ein **systemd-Benutzerdienst**: Er führt beim Booten `podman compose up -d` aus und stellt damit den kompletten Soll-Zustand her. Das Playbook hat ihn aus der Vorlage `material/ansible/templates/greenbone-compose.service.j2` angelegt und eingeschaltet (Variable `gb_autostart`). Damit der Dienst ohne Anmeldung startet, braucht es `linger` (ebenfalls Playbook, Admin-Teil).

```bash
systemctl --user cat greenbone-compose.service    # die erzeugte Unit, oben "Ansible managed"
systemctl --user is-enabled greenbone-compose.service podman.socket   # enabled, enabled
sudo reboot                                       # Neustart selbst braucht sudo
# nach dem Neustart (ca. 2 Minuten warten), wieder als schulung:
systemctl --user status greenbone-compose.service --no-pager                                     # Zustand des Autostart-Dienstes (--no-pager: ohne less)
journalctl --user -u greenbone-compose -b --no-pager | tail -5                                   # Log des Dienstes seit dem letzten Booten (-b), letzte 5 Zeilen
podman ps -a --format '{{.Names}} {{.Status}}' | sed 's/greenbone-community-edition-//' | sort   # alles Up, Daten-Container (healthy)
curl -skI https://127.0.0.1/ | head -1                                                            # HTTP/1.1 200 OK
```

> **Typische Falle:** Der Dienst läuft nach dem Neustart nicht? `loginctl show-user schulung -p Linger` prüfen. Ohne Linger startet der Benutzer-systemd erst, wenn sich `schulung` anmeldet, und beendet sich beim Abmelden wieder.

**Sicherung** der wichtigsten Daten (Datenbank mit Zielen, Aufgaben, Berichten):

```bash
gb exec -T -u postgres pg-gvm pg_dump -Fc gvmd > ~/gvmd-$(date +%F).dump  # Datenbank als Dump (-Fc: komprimiertes Format) aus dem Container in eine Datei auf VM2
ls -lh ~/gvmd-*.dump                            # Dump vorhanden und wie groß?
```

Alternativ ganze Volumes: `podman volume export greenbone-community-edition_psql_data_vol > psql.tar` (nur bei gestopptem Stack konsistent).

## Weiterlesen

Öffentliche Quellen zum Vertiefen (DE = Deutsch, EN = Englisch):

- [Greenbone: Architektur](https://greenbone.github.io/docs/latest/architecture.html) (EN): die Komponenten gvmd, ospd-openvas, openvas, gsad und ihr Zusammenspiel, passend zu „Wie die Greenbone-Container miteinander reden“
- [Greenbone: Workflows mit Containern](https://greenbone.github.io/docs/latest/22.4/container/workflows.html) (EN): Feed-Update, Passwort, gvm-tools, Upgrade
- [GMP-Referenz](https://docs.greenbone.net/API/GMP/gmp-22.7.html) (EN): alle Befehle, die gsad und gvm-tools an gvmd schicken
- [OSP-Referenz](https://docs.greenbone.net/API/OSP/osp-22.4.html) (EN): das Protokoll zwischen gvmd und ospd-openvas
- [Unix-Domain-Sockets (`unix(7)`)](https://man7.org/linux/man-pages/man7/unix.7.html) (EN): wie Sockets im Dateisystem funktionieren, Rechte inklusive
- [`podman compose`](https://docs.podman.io/en/latest/markdown/podman-compose.1.html) (EN): wie der Compose-Provider gewählt wird
- [Compose-Spezifikation](https://compose-spec.io/) (EN): `depends_on`, `condition`, `deploy.restart_policy` im Detail
- [systemd.timer](https://www.freedesktop.org/software/systemd/man/latest/systemd.timer.html) (EN): `OnCalendar`, `Persistent`, für den Feed-Timer an Tag 7
- [BSI: Quantentechnologien und quantensichere Kryptografie](https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Informationen-und-Empfehlungen/Quantentechnologien-und-Post-Quanten-Kryptografie/quantentechnologien-und-quantensichere-kryptografie_node.html) (DE): Einschätzung und Empfehlungen des BSI, u. a. zum hybriden Einsatz
- [BSI-Broschüre „Kryptografie quantensicher gestalten“](https://www.bsi.bund.de/SharedDocs/Downloads/DE/BSI/Publikationen/Broschueren/Kryptografie-quantensicher-gestalten.pdf?__blob=publicationFile&v=6) (DE, PDF): Grundlagen, Entwicklungen, Empfehlungen für die Migration
- [BSI TR-02102](https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Standards-und-Zertifizierung/Technische-Richtlinien/TR-nach-Thema-sortiert/tr02102/tr02102_node.html) (DE/EN): Technische Richtlinie zu empfohlenen Verfahren und Schlüssellängen, inkl. TLS und SSH
- [NIST FIPS 203 (ML-KEM)](https://csrc.nist.gov/pubs/fips/203/final) und [FIPS 204 (ML-DSA)](https://csrc.nist.gov/pubs/fips/204/final) (EN): die Post-Quanten-Standards
- [EU: Post-Quanten-Kryptografie](https://digital-strategy.ec.europa.eu/de/policies/post-quantum-cryptography) (DE) und [EU-Roadmap zur Umstellung](https://digital-strategy.ec.europa.eu/en/library/coordinated-implementation-roadmap-transition-post-quantum-cryptography) (EN): Zeitplan 2026/2030/2035
- [Ansible: Getting started](https://docs.ansible.com/ansible/latest/getting_started/index.html) (EN): Steuerknoten, Inventar, erstes Playbook
- [Ansible: Playbook-Handbuch](https://docs.ansible.com/ansible/latest/playbook_guide/index.html) (EN): Plays, Variablen, Templates, Handler, Tags, `--check`/`--diff`
- [Module von ansible.builtin](https://docs.ansible.com/ansible/latest/collections/ansible/builtin/index.html) (EN): `dnf`, `copy`, `template`, `systemd`, `get_url`, `lineinfile` mit allen Optionen
- [nginx: ngx_http_ssl_module](https://nginx.org/en/docs/http/ngx_http_ssl_module.html) (EN): `ssl_protocols`, `ssl_ecdh_curve` und weitere TLS-Einstellungen
- [OpenSSH: Post-Quantum Cryptography](https://www.openssh.org/pq.html) (EN): warum OpenSSH auf hybriden Schlüsselaustausch setzt

## Kontrollfragen Tag 6

1. Was passiert technisch, wenn du `podman compose up -d` aufrufst? Welche Rolle spielt der Socket `podman.socket` des Benutzers?
2. Warum verwenden wir `docker-compose` als Provider, obwohl keine Docker-Engine installiert ist?
3. `gvmd` startet nicht. Nenne die Diagnose-Schritte in sinnvoller Reihenfolge.
4. Woran erkennst du, dass der Feed vollständig geladen ist? (zwei Wege)
5. Welche Absender-IP sieht das Ziel bei einem Scan von VM2 aus, und welcher Prozess sorgt rootless dafür?
6. Wie sorgst du dafür, dass der rootless-Stack nach einem Reboot wieder läuft, obwohl sich niemand anmeldet?
7. Warum macht man den Snapshot heute erst **nach** dem Laden des Feeds?
8. Nenne die drei Wege, auf denen die Greenbone-Container miteinander reden, mit je einem Beispiel. Warum hat nur nginx einen veröffentlichten Port?
9. Welche drei Dinge muss der Admin einmalig vorbereiten, damit Greenbone rootless läuft, und warum?
10. Warum soll man rootless keine ganzen Netzbereiche mit einem TCP-Alive-Test scannen?
11. Was bedeutet „harvest now, decrypt later“, und warum ist der Schlüsselaustausch dringender als die Signaturen?
12. Was bewirken `ssl_protocols TLSv1.3` und `ssl_ecdh_curve X25519MLKEM768`, und wie weist du beides nach?
13. Was heißt „idempotent“, und woran erkennst du es im Ergebnis eines Ansible-Laufs?
14. Warum besteht das Playbook aus zwei Plays mit unterschiedlichem `become`? Was würde passieren, wenn der Benutzer-Teil mit `become: true` liefe?
15. Du willst übergangsweise `X25519` erlauben. Wo änderst du das, und warum nicht direkt in `~/greenbone/compose.tls-pq.yaml` auf VM2?

## Tagesabschluss

- Eselsbrücken zu Tag 6 wiederholen (Kapitel „Eselsbrücken – Befehle, die hängen bleiben“)
- Playbook-Änderungen des Tages (z. B. Variablen) sichern – in der Praxis als Git-Commit
- Feed-Status „Current“ für alle Feeds sicherstellen (notfalls bis zum Morgen laufen lassen)
- Tageslog, **Snapshot `t6-greenbone-podman`**

# Tag 7 – Schwachstellenscan, Auswertung, Behebung, Betrieb und Abschluss

**Schritt 5** · Scanner: VM2 `lab-podman` · Ziel: VM1 `lab-docker` (192.168.56.10)

## Lernziele

- Ziel, Portliste und Aufgabe in Greenbone anlegen und einen Scan starten
- den Scan auf Container-Ebene beobachten (Logs, Ressourcen, Netzwerk)
- einen Bericht lesen: Severity, QoD, CVE, Lösungsvorschlag
- Befunde **ohne Ausnutzung** nachvollziehen (Banner, unauthentifizierter Zugriff)
- das Ziel „patchen“ (neues Image) und die Behebung per Re-Scan und Delta-Bericht nachweisen
- Greenbone im Alltag betreiben: Feed-Update, Sicherung, Updates, Aufräumen
- Greenbone **skalieren**: einen zweiten OpenVAS-Scanner an denselben gvmd hängen, zwei Scans parallel laufen lassen und eine zweite, getrennte Instanz über den Projektnamen planen
- die Abschlussprüfung selbstständig bestehen

## Zeitplan

| Zeit | Block |
|---|---|
| 09:00 | Kontrolle: Feed-Status „Current“, alle Container gesund, Ziel auf VM1 erreichbar |
| 09:20 | Hands-on 1: Portliste, Ziel und Aufgabe anlegen |
| 09:50 | Hands-on 2: Scan starten und auf Container-Ebene beobachten |
| 10:45 | Theorie: Wie liest man einen Schwachstellenbericht? |
| 11:15 | Hands-on 3: Bericht auswerten, Befunde nachvollziehen |
| 12:00 | Mittag |
| 13:00 | Hands-on 4: Ziel patchen, Re-Scan, Delta-Bericht |
| 13:45 | Hands-on 5: Betrieb – Feed-Update, Sicherung, GMP auf der Kommandozeile |
| 14:20 | Hands-on 6: **Greenbone skalieren** – zweiter Scanner, parallele Scans, zweite Instanz |
| 15:00 | **Abschlussprüfung** (praktisch, ca. 60 min) |
| 16:00 | Prüfungsfragen mündlich, Feedback, Ausblick, Zertifikat |

---

## Vorab-Kontrolle (09:00)

> **Wozu?** Ein Scan dauert. Wer vorher prüft, ob Stack, Feed und Ziel bereit sind, verliert keine Stunde mit einem Scan, der ins Leere läuft.
> **Was passiert?** Auf VM2 den Zustand des Stacks und den Weg vom Scanner-Container zum Ziel prüfen, auf VM1 die Ziel-Container.
> **Erfolg erkennst du an:** Alle Greenbone-Dienste laufen, der Feed ist aktuell, und vom Scanner aus sind die Ports 22, 8080 und 6379 auf VM1 offen.

Auf **VM2**:

```bash
bash ~/material/greenbone/gb-status.sh podman          # als schulung, ohne sudo
SCANNER=$(podman ps --filter name=ospd-openvas --format '{{.Names}}')  # Namen des Scanner-Containers merken
podman exec $SCANNER bash -c 'for p in 22 8080 6379; do timeout 3 bash -c "</dev/tcp/192.168.56.10/$p" && echo "Port $p offen" || echo "Port $p zu"; done'  # aus dem Scanner heraus drei Ports des Ziels prüfen (Schleife über 22, 8080, 6379)
```

Auf **VM1**:

```bash
docker ps --filter label=kurs.rolle=scan-ziel --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'  # nur die Ziel-Container (Label), mit Image, Status und Ports
```

In der Oberfläche (Tunnel `ssh -L 8443:127.0.0.1:443 schulung@192.168.56.20`, Browser `https://127.0.0.1:8443`): *Administration → Feed Status* zeigt überall **Current**.

## Hands-on 1 – Portliste, Ziel, Aufgabe

> **Wozu?** Ein Scan ist nur so gut wie seine Einstellungen: Welche Ports, welche Adresse, welcher Alive-Test, welche Scan-Konfiguration.
> **Was passiert?** Eine eigene kleine Portliste, ein Ziel mit begründeten Einstellungen und eine Aufgabe anlegen.
> **Erfolg erkennst du an:** Die Aufgabe steht startbereit in der Liste und verweist auf das richtige Ziel und die eigene Portliste.

### Portliste

Die Standardliste „All IANA assigned TCP“ enthält 8080 und 6379. Zum Üben legen wir eine eigene, kleine Liste an. Das macht den Scan schneller und zeigt, wie Portlisten funktionieren:

*Configuration → Port Lists → New Port List*

- Name: `labor-ports`
- Port Ranges: `T:1-1024,6379,8080`

### Ziel

*Configuration → Targets → New Target*

| Feld | Wert | Begründung |
|---|---|---|
| Name | `vm1-lab-docker` | |
| Hosts | `192.168.56.10` | **IP der VM**, nicht die Container-IP 172.30.0.x (Tag 4: Netze sind isoliert, von VM2 aus ohnehin nicht routbar) |
| Port List | `labor-ports` | |
| Alive Test | `ICMP Ping` | VM1 antwortet auf Ping. Blockiert eine Firewall ICMP: „Consider Alive“. **Keinen TCP-Alive-Test** wählen: rootless meldet pasta auch nicht vorhandene Hosts als erreichbar (Tag 6, Hands-on 5) |
| Credentials | keine | Unauthentifizierter Scan = Sicht eines Angreifers im Netz |

### Aufgabe

*Scans → Tasks → New Task*

| Feld | Wert |
|---|---|
| Name | `scan-vm1-vorher` |
| Scan Targets | `vm1-lab-docker` |
| Scanner | `OpenVAS Default` |
| Scan Config | `Full and fast` |
| Min QoD | 70 % (Standard) |

Speichern.

## Hands-on 2 – Scan starten und beobachten

> **Wozu?** Hier kommt die Woche zusammen: Container-Logs, Ressourcen und Netzwerk-Mitschnitt zeigen, was ein Scanner wirklich tut.
> **Was passiert?** Den Scan starten und in drei Fenstern zusehen: Scanner-Logs auf VM2, Ressourcen auf VM2, eingehende Pakete am Ziel auf VM1.
> **Erfolg erkennst du an:** Am Ziel kommen Pakete mit der Absender-IP von VM2 an, und die Aufgabe erreicht `Done`.

In der Task-Liste auf **Start** (▶) klicken. Status: *Requested → Queued → 1 % … → Done*. Bei der kleinen Portliste dauert das ca. 10–30 Minuten.

Währenddessen in **drei SSH-Fenstern** auf Container-Ebene zusehen (genau dafür war die Woche da):

```bash
# Fenster 1 (VM2): Scanner-Logs
gb logs -f --since 1m ospd-openvas openvas      # Logs von Scanner-Dienst und openvas-Logcontainer live, ab der letzten Minute
#   "Starting scan …", "Vulnerability scan … started for host: 192.168.56.10", "… finished"

# Fenster 2 (VM2): Ressourcen
watch -n5 "podman stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}' | grep -E 'NAME|openvas|redis|gvmd|pg-gvm'"  # alle 5 s neu: CPU und RAM der wichtigsten Greenbone-Container

# Fenster 3 (VM1): Was kommt beim Ziel an?
sudo tcpdump -ni any host 192.168.56.20 -c 50   # alle Pakete von bzw. an VM2 mitschneiden, nach 50 Paketen aufhören
docker logs -f ziel-web          # Zugriffe des Scanners im Apache-Log
```

Fragen an den TN während des Scans:

- Welche **Absender-IP** steht im Apache-Log von `ziel-web`? Erwartet: `192.168.56.20` (VM2). Warum nicht die Container-IP des Scanners (10.89.0.x)? → MASQUERADE auf VM2 ersetzt die Quelle. Das DNAT auf VM1 ändert danach nur das **Ziel** (192.168.56.10:8080 → 172.30.0.10:80), die Quelle bleibt erhalten.
- Gegenprobe: Ein `curl localhost:8080` **auf VM1** erscheint im Log mit `172.30.0.1` (Gateway des Zielnetzes). Lokale Zugriffe laufen über den `docker-proxy`.
- Welcher Container braucht jetzt am meisten CPU?

## Theorie – Einen Schwachstellenbericht lesen (30 min)

| Begriff | Bedeutung |
|---|---|
| **Severity (CVSS)** | 0–10. Bei Greenbone: Log (0), Low (0,1–3,9), Medium (4,0–6,9), High (7,0–8,9), Critical (9,0–10) |
| **QoD** (Quality of Detection) | Wie sicher ist der Befund? 99–100 % = aktiv nachgewiesen, 80 % = Versions-/Bannerprüfung, 30 % = Vermutung |
| **NVT / VT** | einzelner Test aus dem Feed, mit OID |
| **CVE** | weltweit eindeutige Kennung einer Schwachstelle (z. B. CVE-2021-41773) |
| **Detection Method** | wie der Befund zustande kam (z. B. „Version check“) |
| **Solution Type** | VendorFix (Update), Mitigation, Workaround, WillNotFix |
| **Override** | Befund bewusst umbewerten (z. B. False Positive) – mit Begründung |
| **Delta-Bericht** | Vergleich zweier Berichte: neu / behoben / unverändert |

**Wichtig:** Ein Scan ist eine Momentaufnahme. Kein Befund heißt nicht „sicher“, sondern „nichts gefunden mit diesen Tests, Ports und Rechten“.

## Hands-on 3 – Bericht auswerten

> **Wozu?** Ein Bericht ist erst nützlich, wenn man ihn lesen, Befunde nachprüfen und Fehlalarme erkennen kann.
> **Was passiert?** Befunde nach Schweregrad sortieren, mit den erwarteten Befunden vergleichen, zwei Befunde ohne Ausnutzung von Hand bestätigen und den Bericht exportieren.
> **Erfolg erkennst du an:** Du kannst die Apache- und Redis-Befunde mit `curl` bzw. `redis-cli` bestätigen und den Bericht als Datei vorzeigen.

*Scans → Reports* → neuester Bericht → Reiter **Results**, nach Severity sortieren.

**Erwartete Befunde (Beispiele, Namen variieren mit dem Feed-Stand):**

| Port | Befund (sinngemäß) | Severity | Herkunft |
|---|---|---|---|
| 8080/tcp | Apache HTTP Server 2.4.49 – mehrere Schwachstellen (u. a. CVE-2021-41773, CVE-2021-42013 und weitere 2.4.x-CVEs) | High/Critical | Version 2.4.49 aus dem Banner |
| 6379/tcp | Redis-Server ohne Passwort / unauthentifizierter Zugriff | High | Verbindungstest |
| 6379/tcp | veraltete Redis-Version mit bekannten CVEs | Medium–High | Version |
| 8080/tcp | Webserver gibt detaillierte Versionsinformationen preis | Log/Low | `ServerTokens Full` |
| 22/tcp | Informationen zum SSH-Server, unterstützte Algorithmen | Log/Low | Banner/Handshake |
| general | TCP-Timestamps, OS-Erkennung | Low/Log | Netzwerk-Stack von VM1 |

Für jeden der drei wichtigsten Befunde füllt der TN eine Zeile dieser Tabelle aus (Tageslog):

| Befund | CVE(s) | Severity | QoD | Lösungsvorschlag laut Bericht | eigene Prüfung (Befehl + Ergebnis) |
|---|---|---|---|---|---|

### Befunde nachvollziehen – ohne etwas auszunutzen

Ein Scanner kann irren. Deshalb prüft man die **Grundlage** eines Befunds selbst nach, ohne die Schwachstelle anzugreifen:

```bash
# Von VM2 aus: welche Version meldet der Webserver?
curl -sI http://192.168.56.10:8080 | grep -i '^server'  # -I: nur die Kopfzeilen der Antwort; grep: nur die Zeile "Server:"
#   Server: Apache/2.4.49 (Unix)       → bestätigt die Versionsprüfung

# Auf VM1: die Version direkt im Container ablesen (Shell im Container!)
docker exec -it ziel-web httpd -v               # Apache-Version direkt im Container

# Von VM2 aus: verlangt Redis eine Anmeldung?
podman run --rm docker.io/library/redis:7.4 redis-cli -h 192.168.56.10 ping  # Wegwerf-Container mit redis-cli: verlangt der Server auf VM1 ein Passwort?
#   PONG                               → keine Authentifizierung nötig (Befund bestätigt)
```

Die CVE-Beschreibungen liest der TN in der Oberfläche (*SecInfo → CVEs*, dort ist die CVE-Datenbank aus dem SCAP-Feed) oder bei der NVD (nvd.nist.gov). Frage: Welche Apache-Version behebt die Lücken laut Bericht?

### Bericht exportieren

Oben im Bericht **Download** → Format „PDF“ bzw. „Anonymous XML“/„CSV Results“. Kurz besprechen, wer in der Praxis welches Format braucht (Management: PDF, Ticketsystem: CSV/XML).

## Hands-on 4 – Patchen, Re-Scan, Delta-Bericht

> **Wozu?** Scannen allein macht nichts sicherer. Der Kreislauf finden, beheben, erneut prüfen ist der eigentliche Zweck.
> **Was passiert?** Auf VM1 das Ziel mit einer Compose-Ergänzung aktualisieren (neuer Apache, weniger Preisgabe, Redis mit Passwort), erneut scannen und beide Berichte vergleichen.
> **Erfolg erkennst du an:** Der Delta-Bericht zeigt die Apache- und Redis-Befunde als behoben.

Auf **VM1** wird das Ziel mit einem **Override-Compose-File** aktualisiert (`material/ziel/compose.patch.yaml`):

```yaml
services:
  web:
    build:
      args:
        HTTPD_VERSION: "2.4"          # aktuelle 2.4.x-Version
        SERVER_TOKENS: "Prod"         # nur noch "Server: Apache"
        SERVER_SIGNATURE: "Off"
    image: localhost/lab-ziel-web:2.4-gepatcht
  redis:
    image: docker.io/library/redis:7.4
    command: ["redis-server", "--requirepass", "Labor-Redis-2026!", "--protected-mode", "yes"]
```

```bash
cd ~/ziel                                                              # Ordner des Ziels
cp ~/material/ziel/compose.patch.yaml .                                # Ergänzungsdatei für den gepatchten Stand holen
docker compose -f compose.yaml -f compose.patch.yaml config | less     # das zusammengeführte Ergebnis ansehen
docker compose -f compose.yaml -f compose.patch.yaml up -d --build     # mit Ergänzung starten; --build baut die geänderten Images vorher neu
docker ps --filter label=kurs.rolle=scan-ziel --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}'  # läuft jetzt das neue Image?
curl -sI http://localhost:8080 | grep -i '^server'       # Server: Apache
docker exec ziel-web httpd -v | head -1                  # Apache/2.4.7x
docker exec ziel-redis redis-cli ping                    # NOAUTH Authentication required.
```

> **Container sind Wegwerfware (Tag 2):** Wir haben nichts im laufenden Container verändert, sondern ein **neues Image** gebaut und den Container ersetzt. So patcht man Container: neues Image, neuer Container, alter wird verworfen.

Auf **VM2** in Greenbone:

1. Die Aufgabe `scan-vm1-vorher` **klonen** (Klon-Symbol) und in `scan-vm1-nachher` umbenennen, starten
2. Nach Abschluss: *Scans → Reports*, beide Berichte markieren bzw. im neuen Bericht **Delta** wählen und mit dem alten vergleichen
3. Ergebnis: Die Apache- und Redis-Befunde sind als **„Gone“** (behoben) markiert

**Aufgabe 4.1:** Welche Befunde sind geblieben? Sind sie relevant oder akzeptabel? Lege für einen akzeptierten Befund testweise einen **Override** mit Begründung an.

**Aufgabe 4.2 (Rückweg):** Setze das Ziel wieder auf den verwundbaren Stand zurück (für spätere Übungen):

```bash
docker compose -f compose.yaml up -d --build --force-recreate --renew-anon-volumes  # wieder ohne Patch; neu erzeugen und dabei anonyme Volumes verwerfen
```

Ohne `--renew-anon-volumes` bleibt `ziel-redis` in einer Neustart-Schleife hängen (`docker logs ziel-redis` → „Can't handle RDB format version 12“). Grund: Das Redis-Image legt `/data` als **anonymes Volume** an. Compose übernimmt dieses Volume beim Neuerzeugen des Containers, und Redis 5 kann die Datei, die Redis 7.4 dort geschrieben hat, nicht lesen. Lehre: Auch Volumes, die man nie angelegt hat, überleben einen Container. Bei einem Downgrade müssen sie bewusst verworfen werden.

## Hands-on 5 – Betrieb

> **Wozu?** Ein Scanner im Dauerbetrieb braucht einen aktuellen Feed, Software-Updates, eine Kommandozeile für Automatisierung und Ordnung.
> **Was passiert?** Das Feed-Update erst von Hand, dann per Skript und als Bonus täglich per Timer, dazu Stack-Update, GMP über `gvm-tools` und Aufräumen.
> **Erfolg erkennst du an:** Der Feed-Status zeigt neue Versionen, das Skript läuft ohne Fehler durch, und `gvm-tools` liefert Antworten von gvmd.

### Feed-Update (der TN führt es selbst durch)

Greenbone veröffentlicht täglich neue Schwachstellentests. Ein Scanner mit altem Feed findet neue Lücken nicht. **Das Feed-Update gehört deshalb zum Pflichtprogramm des Betriebs.**

**Wichtig zu wissen:**

- In der Community Edition gibt es **keinen „Update“-Knopf** in der Oberfläche. *Administration → Feed Status* zeigt den Stand nur an.
- Der Feed kommt als **Container-Images** aus `registry.community.greenbone.net` (nicht per rsync). Update heißt: Daten-Images neu ziehen, Daten-Container neu erzeugen (sie kopieren den Feed in die Volumes), Scanner neu laden lassen.
- **Falle:** ospd-openvas nicht neu starten, während er VTs lädt oder gvmd gerade Feeds übernimmt, sonst beginnt alles von vorn. Während der Übernahme keine Scans starten.

#### Teil A – Schritt für Schritt von Hand (verstehen)

```bash
DATA="vulnerability-tests notus-data scap-data cert-bund-data dfn-cert-data data-objects report-formats gpg-data"  # Liste der Feed-Dienste in einer Variable

# 1. Stand vorher: Oberfläche → Administration → Feed Status (Versionen notieren)
# 2. Neue Feed-Images holen
gb pull $DATA                                                                     # nur die Feed-Images neu ziehen
podman images --format '{{.Repository}} {{.Created}}' | grep -E 'vulnerability-tests|scap-data'  # Erstellungsdatum der Images: sind sie neu?

# 3. Lädt der Scanner gerade? Die letzte Meldung muss "Finished loading VTs" oder "VTs were up to date" sein:
gb logs ospd-openvas | grep -E 'Loading VTs|Finished loading VTs|VTs were up to date' | tail -1  # letzte Lade-Meldung des Scanners

# 4. Daten-Container mit den neuen Images neu erzeugen (nur diese, ohne Abhängigkeiten!)
gb up -d --no-deps $DATA                                                          # nur die Daten-Container neu erzeugen, abhängige Dienste nicht anfassen
gb ps --format 'table {{.Service}}\t{{.Status}}' | grep -E 'data|tests|formats'   # auf (healthy) warten

# 5. Scanner neu starten, damit er die neuen VTs lädt
gb restart ospd-openvas openvasd                # Scanner und Notus-Dienst neu starten
gb logs -f ospd-openvas            # "Loading VTs …" → "Finished loading VTs. The VT cache has been updated from version X to Y"
                                   # (ohne neue VTs stattdessen: "VTs were up to date. Feed version is …")

# 6. gvmd übernimmt die neuen Daten selbst (kann bei SCAP 10–30 min dauern):
gb logs -f gvmd | grep -iE 'update|sync'        # Übernahme durch gvmd mitlesen
# 7. Stand nachher: Feed Status → alle Einträge "Current", neue Versionsnummern
```

Fragen an den TN: Warum `--no-deps`? (Sonst prüft Compose auch gvmd & Co. und erzeugt sie womöglich neu.) Warum gehen beim Neuerzeugen der Daten-Container keine Scan-Ergebnisse verloren? (Ergebnisse liegen in PostgreSQL im Volume `psql_data_vol`; die Daten-Container füllen nur die Feed-Volumes.)

#### Teil B – mit dem Skript (Alltag)

`material/greenbone/feed-update.sh` macht dieselben Schritte und prüft dabei, ob überhaupt neue Daten da sind, ob der Scanner gerade lädt und ob gvmd noch übernimmt:

```bash
cp ~/material/greenbone/feed-update.sh ~/greenbone/                           # Skript neben die Compose-Dateien legen
GMP_PASSWORD='Labor-Greenbone-2026!' bash ~/greenbone/feed-update.sh          # ohne sudo!
```

Typische Ausgabe:

```text
==> Feed-Stand vorher
    NVT        202612140553
    SCAP       202612140222
    ...
==> 1/5 Neue Feed-Images ziehen
    neu:      vulnerability-tests
    aktuell:  scap-data
    ...
==> 2/5 Prüfen, ob ospd-openvas gerade VTs lädt
==> 3/5 Daten-Container neu erzeugen: vulnerability-tests notus-data
==> 4/5 Scanner neu starten (neue VTs/Notus-Daten)
==> 5/5 Warten, bis ospd-openvas die VTs geladen hat (einige Minuten)
    … Finished loading VTs. The VT cache has been updated from version … to …
==> Feed-Stand nachher
```

Gibt es nichts Neues, endet das Skript mit „Keine neuen Feed-Daten – nichts zu tun“. Zum Üben erzwingt `FORCE=1` den kompletten Durchlauf:

```bash
FORCE=1 GMP_PASSWORD='Labor-Greenbone-2026!' bash ~/greenbone/feed-update.sh  # FORCE=1: auch ohne neue Images alles einmal durchlaufen
```

Mit `sudo` gestartet findet das Skript den Stack nicht und bricht mit einem Hinweis ab: Ein rootless-Stack ist nur für seinen Besitzer sichtbar.

Ohne `GMP_PASSWORD` funktioniert das Skript auch. Es zeigt dann nur keine Versionen an und wartet nicht auf die Übernahme durch gvmd.

#### Teil C – automatisch jeden Tag (Bonus)

Vorlagen: `material/greenbone/greenbone-feed-update.service` und `.timer` (täglich 03:00, `OnCalendar=*-*-* 03:00:00`). Beide sind **Benutzer-Units**: Sie liegen in `~/.config/systemd/user/`, werden mit `systemctl --user` verwaltet und laufen dank Linger (Tag 6) auch ohne Anmeldung. Die Installationsschritte stehen im Kopf der `.timer`-Datei, keiner davon braucht sudo. `Persistent=true` sorgt dafür, dass ein verpasster Lauf (VM war um 03:00 aus) direkt nach dem nächsten Start nachgeholt wird.

> **03:00 nach welcher Uhr?** systemd nimmt die Zeitzone der VM. Bei der grafischen Installation ist das meist Europe/Berlin, Cloud-Images stehen dagegen auf UTC (dann liefe der Timer um 04:00 bzw. im Sommer um 05:00 deutscher Zeit). Prüfen und ggf. umstellen:
>
> ```bash
> timedatectl | grep 'Time zone'                # Zeitzone der VM anzeigen
> sudo timedatectl set-timezone Europe/Berlin   # auf deutsche Zeit umstellen
> ```

> **Keine Scans um 03:00 planen.** Gibt es neue Feed-Daten, startet das Skript `ospd-openvas` neu, ein laufender Scan würde dabei abgebrochen. Zeitpläne für Scans daher frühestens ab ca. 04:00 legen.

Danach:

```bash
systemctl --user list-timers greenbone-feed-update.timer        # NEXT: morgen 03:00
systemctl --user start greenbone-feed-update.service           # sofort einmal auslösen
journalctl --user -u greenbone-feed-update.service -f          # Protokoll
```

### Software-Update des Stacks

```bash
cd ~/greenbone                            # Ordner des Stacks
curl -f -L -o compose.yaml.neu https://greenbone.github.io/docs/latest/_static/compose.yaml  # neue Fassung der offiziellen Compose-Datei unter anderem Namen holen
diff compose.yaml compose.yaml.neu        # Änderungen lesen!
mv compose.yaml.neu compose.yaml          # neue Datei übernehmen
gb pull && gb up -d                       # neue Images holen, geänderte Container neu erzeugen
```

Vorher Snapshot bzw. Datenbanksicherung (Tag 6, Hands-on 7).

### Greenbone über die Kommandozeile (GMP)

Der Dienst `gvm-tools` in der Compose-Datei enthält `gvm-cli`. Er spricht über den Unix-Socket von gvmd:

```bash
GMP='--gmp-username admin --gmp-password Labor-Greenbone-2026!'  # Anmeldedaten in einer Variable (Labor! Für Skripte gvm-tools.conf verwenden)
gb run --rm --no-deps gvm-tools gvm-cli $GMP socket --xml '<get_version/>'  # Wegwerf-Container mit gvm-cli spricht über den Socket mit gvmd: Version abfragen
gb run --rm --no-deps gvm-tools gvm-cli $GMP socket --pretty --xml '<get_tasks/>' | grep -E '<name>|<status>|<progress>'  # alle Aufgaben, nur Name, Status, Fortschritt
gb run --rm --no-deps gvm-tools gvm-cli $GMP socket --pretty --xml '<get_feeds/>' | grep -E '<type>|<version>|currently_syncing'  # Feed-Stände, und ob gvmd gerade übernimmt
```

> **Immer `--no-deps`!** Ohne diese Option prüft Compose die Abhängigkeiten von `gvm-tools` (gvmd, ospd-openvas) und kann sie dabei **neu anlegen**. Im Test hat das einen laufenden gvmd ersetzt; er war danach etwa eine Minute nicht erreichbar.

Das Passwort steht hier im Klartext in der Kommandozeile (in `ps` und der History sichtbar). Für Skripte daher `~/.config/gvm-tools.conf` verwenden. Diskussion: Wo sonst landen Passwörter versehentlich?

### Aufräumen (Übersicht behalten!)

```bash
podman image prune                       # alte Feed-Images nach Updates
podman system df                         # Platzbedarf von Images, Containern, Volumes
docker image prune                       # VM1
```

## Hands-on 6 – Greenbone skalieren: mehrere OpenVAS-Scanner

> **Wozu?** Ein Scanner arbeitet seine Ziele nacheinander bzw. mit begrenzter Parallelität ab. Wer viele Netze prüfen muss oder Scans für verschiedene Abteilungen trennen will, braucht **mehr Scanner** oder **mehrere Instanzen**. An Tag 2 hast du gesehen, dass man zustandsbehaftete Dienste nicht einfach mit `--scale` vervielfacht. Hier siehst du, wie es richtig geht.
> **Was passiert?** Per Playbook-Variable kommt ein zweiter Scanner `ospd-openvas-2` mit eigenem redis dazu. gvmd bekommt ihn als „OpenVAS Scanner 2“ angemeldet. Zwei Aufgaben laufen gleichzeitig auf beiden Scannern. Zum Schluss planen wir eine zweite, komplett getrennte Greenbone-Instanz über einen anderen Projektnamen.
> **Erfolg erkennst du an:** `gvmd --get-scanners` listet zwei OpenVAS-Scanner, `--verify-scanner` meldet für beide eine Version, und zwei Aufgaben stehen gleichzeitig auf „Running“, jede auf einem anderen Scanner.

### Theorie – Was lässt sich an Greenbone skalieren? (10 min)

Erinnerung an das Gesamtbild von Tag 6: **gvmd** ist das Gehirn (Aufgaben, Ziele, Berichte in PostgreSQL), **ospd-openvas + openvas + redis** sind die Hände, die tatsächlich scannen.

| Baustein | vervielfachen? | Begründung |
|---|---|---|
| nginx, gsad | nicht nötig | reichen nur Klicks weiter, kaum Last |
| gvmd + pg-gvm | **nein** | eine Datenbank = ein Gehirn. Zwei gvmd auf derselben Datenbank würden sich gegenseitig Aufgaben wegnehmen |
| **ospd-openvas + redis** | **ja**, als **zusätzlicher Scanner** | macht die eigentliche Arbeit. gvmd kann beliebig viele Scanner verwalten; jede Aufgabe sagt, welcher Scanner sie ausführt |
| Feed-Container | nein | liefern nur Dateien, die sich alle Scanner teilen |

Drei Wege, mehr Scan-Leistung zu bekommen:

| Weg | Wie | Wann sinnvoll |
|---|---|---|
| **vertikal** | VM mit mehr CPU/RAM; in der Aufgabe *Maximum concurrently scanned hosts* und *… executed NVTs per host* erhöhen | erster Schritt, solange eine VM reicht |
| **mehr Scanner an einem gvmd** (horizontal) | zusätzlicher `ospd-openvas` mit eigenem redis, in gvmd angemeldet | viele Ziele, Scans parallel, **eine** Oberfläche und **ein** Berichtsarchiv. In der kommerziellen Greenbone-Version heißen solche Scanner „Sensoren“ und stehen oft in anderen Netzsegmenten |
| **mehrere komplette Instanzen** | gleiche `compose.yaml`, **anderer Projektname** (`-p`) | strikte Trennung: Test und Produktion, verschiedene Mandanten, Ausprobieren eines Updates |

**Warum nicht einfach `gb up -d --scale ospd-openvas=2`?** (Gedankenexperiment, nicht ausführen) Beide Kopien hängen dieselben Volumes ein. Sie würden **denselben Socket** `/run/ospd/ospd-openvas.sock` und dieselbe PID-Datei anlegen wollen, und beide würden ihre VTs in **denselben redis** laden. gvmd könnte die zwei Kopien außerdem nicht unterscheiden: Er kennt Scanner über ihren Socket-Pfad, nicht über Container. Ein zweiter Scanner braucht also:

1. einen **eigenen redis** (VT-Cache und Daten der laufenden Scans),
2. einen **eigenen Socket-Namen** und eine eigene PID-Datei,
3. einen **Eintrag in gvmd**, damit Aufgaben ihn auswählen können.

Genau das steht in `material/greenbone/compose.scanner2.yaml`:

```text
            gvmd ──OSP──► /run/ospd/ospd-openvas.sock   ─► ospd-openvas    ─► redis-server    (Scanner 1, "OpenVAS Default")
              │    ╲
              │     ╲OSP► /run/ospd/ospd-openvas-2.sock ─► ospd-openvas-2  ─► redis-server-2  (Scanner 2, "OpenVAS Scanner 2")
              │          (beide Sockets im selben Volume ospd_openvas_socket_vol – an gvmd ändert sich nichts)
        gemeinsam: vt_data_vol (NVTs), notus_data_vol, openvas_data_vol (openvas.conf), openvasd (Notus)
```

### 6a – Zweiten Scanner per Playbook ausrollen

Wie an Tag 6 ändern wir den Stack nicht von Hand, sondern über eine Variable im Playbook (`gb_scanner2`, Standard `false`).

Auf **VM1**:

```bash
cd ~/material/ansible                                  # hier liegen Playbook, Inventar und ansible.cfg
less ../greenbone/compose.scanner2.yaml                # zuerst lesen: zwei neue Dienste, ein neues Volume
ansible-playbook greenbone-podman.yml --tags benutzer --check --diff -e gb_scanner2=true  # Probelauf mit zweitem Scanner
#   --tags benutzer   nur der Benutzer-Teil (kein sudo nötig)
#   --check --diff    Probelauf: zeigt, was sich ÄNDERN WÜRDE, ändert aber nichts
#   -e gb_scanner2=true   Variable nur für diesen Lauf überschreiben
#   Erwartet im Diff: neue Datei compose.scanner2.yaml, Alias gb und greenbone-compose.service
#   bekommen ein drittes "-f …/compose.scanner2.yaml"
ansible-playbook greenbone-podman.yml --tags benutzer -e gb_scanner2=true  # ausführen
#   TASK [Ergänzung compose.scanner2.yaml …]        changed
#   TASK [Zweiten Scanner bei gvmd anmelden …]      changed   ← gvmd --create-scanner
#   RUNNING HANDLER [Stack aktualisieren]           ← up -d: startet redis-server-2 und ospd-openvas-2
```

> **Dauerhaft** wird das erst, wenn du `gb_scanner2: true` **im Playbook** einträgst (und in der Praxis committest). Ein späterer Lauf ohne `-e` würde den zweiten Scanner sonst wieder entfernen (Task „Ohne zweiten Scanner …“, Handler mit `--remove-orphans`). Genau das ist Konfigurationsdrift von Tag 6, nur andersherum.

Auf **VM2** (als `schulung`) nachsehen:

```bash
source ~/.bashrc; alias gb             # Alias neu einlesen und anzeigen: jetzt mit drei -f-Dateien
gb ps --format 'table {{.Service}}\t{{.Status}}' | grep -E 'ospd|redis'  # nur Scanner- und redis-Dienste
#   ospd-openvas     Up …              ← Scanner 1
#   ospd-openvas-2   Up …              ← Scanner 2 (neu)
#   redis-server     Up …
#   redis-server-2   Up …              ← eigener redis für Scanner 2
gb logs -f ospd-openvas-2              # live mitlesen (Strg+C beendet nur das Mitlesen)
#   … Loading VTs. Scans will be [requested|queued] until VTs are loaded …
#   … Finished loading VTs. The VT cache has been updated from version 0 to …   ← nach 1–5 Minuten
gb exec -T gvmd ls -l /run/ospd        # Blick in das gemeinsame Socket-Volume, aus Sicht von gvmd
#   srw-rw-rw- … ospd-openvas.sock      ← Briefkasten von Scanner 1
#   srw-rw-rw- … ospd-openvas-2.sock    ← Briefkasten von Scanner 2
gb exec -T redis-server-2 redis-cli -s /run/redis/redis.sock info keyspace  # Schlüssel in den Datenbanken von redis 2
#   db1:keys=98056 …  db2:keys=190774 … ← Scanner 2 hat die VTs in SEINEN redis geladen
gb exec -T -u gvmd gvmd gvmd --get-scanners 2>/dev/null  # Scanner-Einträge in gvmd
#   08b69003-…  OpenVAS  /run/ospd/ospd-openvas.sock    0  OpenVAS Default
#   aa642028-…  OpenVAS  /run/ospd/ospd-openvas-2.sock  0  OpenVAS Scanner 2
#   (2>/dev/null blendet die Startmeldungen von gvmd aus; die erste Spalte ist die UUID)
gb exec -T -u gvmd gvmd gvmd --verify-scanner=<UUID von Scanner 2> 2>/dev/null  # UUID aus der Liste davor einsetzen
#   Scanner version: OpenVAS 23.x       ← gvmd erreicht den Scanner über den Socket
podman stats --no-stream --format 'table {{.Name}}\t{{.MemUsage}}' | grep -E 'ospd|redis'  # RAM der Scanner und redis-Instanzen
#   Was kostet Scanner 2 im Leerlauf? (Test: ospd ~110 MB + redis ~380 MB ≈ 0,5 GB)
```

Die ausführlichen Logs **beider** `openvas`-Prozesse landen in derselben Datei im gemeinsamen Volume `openvas_log_data_vol` und erscheinen deshalb zusammen in `gb logs openvas`; die Scan-ID am Zeilenanfang zeigt, welcher Scan gemeint ist.

Auch `gb-status.sh` und `feed-update.sh` kennen den zweiten Scanner: Liegt `~/greenbone/compose.scanner2.yaml` vor, startet das Feed-Update **beide** Scanner neu und wartet, bis beide ihre VTs geladen haben.

**Zum Nachschlagen – dieselben Schritte von Hand** (ohne Ansible, z. B. auf einer Docker-VM):

```bash
cp ~/material/greenbone/compose.scanner2.yaml ~/greenbone/            # Ergänzungsdatei neben die compose.yaml legen
alias gb='podman compose -p greenbone-community-edition -f ~/greenbone/compose.yaml -f ~/greenbone/compose.tls-pq.yaml -f ~/greenbone/compose.scanner2.yaml'  # Alias mit drei Compose-Dateien (gilt bis zum Abmelden)
gb up -d                                                               # erzeugt nur die neuen Dienste, der Rest bleibt
gb exec -T -u gvmd gvmd gvmd --create-scanner="OpenVAS Scanner 2" \
   --scanner-type=OpenVAS --scanner-host=/run/ospd/ospd-openvas-2.sock --no-default-certs  # Scanner bei gvmd anmelden (Optionen darunter erklärt)
#   --scanner-type=OpenVAS        Art des Scanners (wie "OpenVAS Default")
#   --scanner-host=<Socket>       ein Pfad statt Rechnername = Verbindung über Unix-Socket
#   --no-default-certs            über einen lokalen Socket braucht es keine TLS-Zertifikate
#                                 (ohne diese Option bricht gvmd mit "cacert.pem: No such file" ab)
#   → "Scanner created."
```

### 6b – Zwei Scans gleichzeitig

In der Oberfläche (*Scans → Tasks*):

1. Die Aufgabe `scan-vm1-vorher` **klonen** und `scan-vm1-scanner1` nennen. Scanner: `OpenVAS Default`.
2. Noch einmal klonen, `scan-vm1-scanner2` nennen und bei **Scanner** `OpenVAS Scanner 2` wählen.
3. Beide kurz hintereinander starten.

Gleichzeitig beobachten:

```bash
# Fenster 1 (VM2): beide Scanner in einem Log-Strom, vorne steht der Dienst
gb logs -f --since 1m ospd-openvas ospd-openvas-2 | grep -iE 'start|finish|192.168'  # beide Scanner-Logs gleichzeitig, gefiltert
# Fenster 2 (VM2): wer arbeitet gerade, wie viel RAM?
watch -n5 "podman stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}' | grep -E 'NAME|ospd|redis|gvmd'"  # alle 5 s: wer braucht CPU und RAM?
# Fenster 3 (VM2): welche Aufgabe läuft auf welchem Scanner? (GMP über gvm-tools, Passwort aus Tag 6)
gb run --rm --no-deps gvm-tools gvm-cli --gmp-username admin --gmp-password 'Labor-Greenbone-2026!' \
   socket --pretty --xml '<get_tasks/>' | grep -E '<name>|<status>|<progress>'  # Aufgaben mit Status und Fortschritt
```

Fragen an den TN:

- Laufen beide Aufgaben wirklich gleichzeitig? Woran siehst du in `podman stats`, dass beide Scanner arbeiten?
- Ist **ein** Ziel mit zwei Scannern schneller gescannt? (Nein: Jede Aufgabe scannt das Ziel vollständig. Mehr Scanner helfen bei **vielen** Zielen, die man auf mehrere Aufgaben verteilt.)
- Was begrenzt jetzt? (CPU und RAM der VM, und gvmd, der alle Ergebnisse in **eine** Datenbank schreibt.)

### 6c – Zweite, komplett getrennte Instanz

Der **Projektname** (`-p`) ist das Präfix aller Container, Netze und Volumes (Tag 2, „Überblick behalten“). Startet man dieselbe `compose.yaml` mit einem anderen Projektnamen, entsteht eine zweite Instanz mit **eigener** Datenbank, **eigenem** Feed, **eigenen** Benutzern. Der einzige Konflikt sind die veröffentlichten Ports von nginx: `127.0.0.1:443` gehört schon Instanz 1. `material/greenbone/compose.instanz2.yaml` legt Instanz 2 deshalb auf `127.0.0.1:8444`.

Erst ein **Trockenlauf** (startet nichts, zeigt nur, was entstehen würde):

```bash
cd ~/greenbone                                          # hier liegen compose.yaml und compose.tls-pq.yaml
cp ~/material/greenbone/compose.instanz2.yaml .         # Ergänzung: nur andere Ports für nginx
alias gb2='podman compose -p greenbone-test -f ~/greenbone/compose.yaml -f ~/greenbone/compose.tls-pq.yaml -f ~/greenbone/compose.instanz2.yaml'  # Kurzform für Instanz 2 (eigener Projektname, eigene Ports)
#   gb2 = Kurzform wie gb, aber Projektname greenbone-test und andere Ports (gilt nur in dieser Shell)
gb2 config | grep -E 'name: greenbone-test' | head -5   # zusammengeführte Konfiguration lesen
#   name: greenbone-test_cert_data_vol      ← alle Volumes mit neuem Präfix = eigene Daten
#   name: greenbone-test_default            ← eigenes Netz
gb2 config | grep -B3 -A1 'published'                  # nginx: host_ip 127.0.0.1, published 8444 → target 443, kein 9392 mehr
```

> **Falle:** Ohne `-p` nimmt Compose den Namen aus der ersten Zeile der `compose.yaml` (`name: greenbone-community-edition`) und **würde Instanz 1 umbauen**. Bei mehreren Instanzen den Projektnamen also immer ausdrücklich angeben.

Was kostet eine zweite Instanz? Sie lädt den **kompletten Feed noch einmal** in eigene Volumes und baut ihre eigene Datenbank auf:

| | zweiter Scanner (6a) | zweite Instanz (6c) |
|---|---|---|
| zusätzlicher Plattenplatz | praktisch keiner | **~25–30 GB** (SCAP-Daten, Datenbank, VTs) |
| zusätzlicher RAM im Leerlauf | ~0,5 GB | **mehrere GB** (eigener gvmd, PostgreSQL, redis), während der Feed-Übernahme deutlich mehr |
| Bereit nach | wenigen Minuten (VTs laden) | wie am ersten Tag: Feed-Übernahme dauert lange |
| Oberfläche / Berichte | eine gemeinsame | zwei getrennte (eigene Benutzer, eigenes Admin-Passwort) |

**Starten nur, wenn die VM es hergibt** (mindestens 8 GB `available` bei `free -h` und 40 GB frei bei `df -h ~`). Auf der Labor-VM mit 12 GB RAM und 80 GB Platte reicht es in der Regel **nicht** für zwei volle Instanzen. Dann bleibt es beim Trockenlauf.

```bash
free -h ; df -h ~                                  # erst prüfen: reicht RAM und Platz?
gb2 up -d                                          # Instanz 2 starten (Images sind schon da, nur die Volumes sind neu)
gb2 ps --format 'table {{.Service}}\t{{.Status}}'  # wie gb ps, nur für Instanz 2
podman volume ls --format '{{.Name}}' | cut -d_ -f1 | sort | uniq -c   # Volumes je Projekt zählen: zwei Projekte
gb2 exec -u gvmd gvmd gvmd --user=admin --new-password='Labor-Test-2026!'   # eigenes Admin-Passwort
# Arbeitsplatz: ssh -L 8445:127.0.0.1:8444 schulung@192.168.56.20  → Browser https://127.0.0.1:8445
gb2 down -v                                        # ⚠️ Instanz 2 samt ALLEN ihren Volumes entfernen – Instanz 1 bleibt unberührt
```

Instanz 2 hat keinen Autostart: Der Dienst `greenbone-compose.service` kennt nur Instanz 1. Für den Dauerbetrieb bräuchte sie einen eigenen Dienst, im Playbook z. B. als zweiter Durchlauf mit `-e gb_project=greenbone-test …`.

**Aufgabe 6.1:** Welche Dienste gibt es nach 6a doppelt, welche nur einmal? Begründe für `gvmd`, `redis-server` und `vulnerability-tests`, warum.

**Aufgabe 6.2 (Gedankenexperiment, Ergebnis aus dem Test):** `gvmd --delete-scanner=<UUID>` löscht einen Scanner **ohne Rückfrage**, auch wenn eine Aufgabe ihn gerade benutzt. Im Test lief der begonnene Scan zu Ende (der Scanner-Prozess hatte ihn schon), danach ließ sich die Aufgabe nicht mehr starten: `Internal error`, und umstellen ging auch nicht (`Status must be New to edit scanner`). In welcher Reihenfolge baust du den zweiten Scanner also sauber zurück (Aufgaben, Scanner-Eintrag, Playbook-Variable), und was lernst du über Befehle, die direkt an der Datenbank vorbei an der Oberfläche arbeiten?

**Aufgabe 6.3 (Gedankenexperiment):** Der zweite Scanner soll in einem **anderen Netzsegment** auf einer eigenen VM stehen. Warum reicht ein Unix-Socket dann nicht mehr (Tag 6, Aufgabe 4b.3)? Was müsste stattdessen zwischen gvmd und Scanner laufen? (Stichworte: TCP, TLS, Zertifikate, `--scanner-host=<IP> --scanner-port=…`)

**Aufgabe 6.4:** Vergleiche mit Tag 2 und Tag 3: Warum klappt `--scale` beim `whoami`-Dienst, `kubectl scale` beim nginx-Deployment, aber nicht beim Greenbone-Scanner?

## Abschlussprüfung (praktisch, ca. 60 min, TN arbeitet allein)

> **Wozu?** Zeigen, dass du den Scanner ohne Anleitung aufsetzen, prüfen und bedienen kannst.
> **Was passiert?** VM2 wird auf einen Snapshot zurückgesetzt; du arbeitest die Aufgaben der Tabelle selbstständig ab.
> **Erfolg erkennst du an:** Jede Aufgabe ist mit einem Befehl oder einer Bildschirmansicht belegt.

Der Trainer setzt VM2 auf den Snapshot `t5-podman` zurück (Podman installiert, kein Greenbone, keine Admin-Vorbereitung aus Tag 6). VM1 bleibt, wie sie ist, ansible-core und der SSH-Schlüssel aus Tag 6 sind dort also vorhanden. Auf VM2 fehlt dagegen der Eintrag in `~/.ssh/authorized_keys`, den Ansible braucht. Wegen der Feed-Ladezeit gibt es alternativ den Snapshot `t6-greenbone-podman`, dann entfallen die Aufgaben 1–3 und werden mündlich erklärt.

| Nr. | Aufgabe | Punkte |
|---|---|---|
| 1 | Von **VM1** aus mit dem Playbook `~/material/ansible/greenbone-podman.yml` VM2 einrichten und den Stack starten: SSH-Zugang für Ansible herstellen (`ansible greenbone -m ping`), Probelauf mit `--check --diff`, Playbook ausführen, mit einem zweiten Lauf die Idempotenz belegen (`changed=0`). Danach auf **VM2** als `schulung` ohne sudo zeigen, dass Linger, Port 443, `DEFAULT:PQ`, Podman-Socket und Compose-Provider stimmen | 10 |
| 2 | Zeigen, welche Container laufen, welche sauber beendet sind und welche ein Problem haben (eine Ausgabe, gefiltert) | 10 |
| 3 | Admin-Passwort auf einen selbst gewählten Wert setzen | 5 |
| 4 | Eine Shell im `ospd-openvas`-Container öffnen und nachweisen, dass Port 8080 auf VM1 erreichbar ist | 10 |
| 5 | Auf VM1 zeigen: die NAT-Regel (DNAT) für Port 8080 und die MASQUERADE-Regel des Zielnetzes | 10 |
| 6 | Oberfläche per SSH-Tunnel öffnen, den Feed-Status zeigen und nachweisen, dass nur TLS 1.3 mit `X25519MLKEM768` angenommen wird | 10 |
| 7 | Ziel (VM1, eigene Portliste) und Aufgabe anlegen, Scan starten | 15 |
| 8 | Den höchsten Befund benennen und seine Grundlage ohne Ausnutzung nachprüfen | 10 |
| 9 | Auf VM1 einen neuen Container `pruefung-web` aus `docker.io/library/nginx:1.27-alpine` nur auf `127.0.0.1:8888` veröffentlichen und begründen, warum ihn der Scanner nicht findet | 10 |
| 10 | Alle Container auf beiden VMs in einer übersichtlichen Tabelle zeigen (Name, Status, Ports) und erklären, wer sie verwaltet (Docker / Podman root / Podman Benutzer) | 10 |
| 11 | Ein Feed-Update starten (von Hand oder mit `feed-update.sh`), erklären, was dabei passiert, und den Feed-Status vorher/nachher zeigen | 10 |
| | **Bestanden ab 77 Punkten (70 %)** | **110** |

### Mündliche Prüfungsfragen (Auswahl)

1. Erkläre einem Kollegen in drei Sätzen, was ein Container ist und was er nicht ist.
2. `docker run -it` vs. `docker exec -it` – wann was?
3. Ein Container startet nicht. Wie gehst du vor?
4. Zeichne den Weg eines Scan-Pakets vom `openvas`-Prozess im Container auf VM2 bis zum Apache im Container auf VM1, mit allen Stellen, an denen Adressen umgeschrieben werden (pasta auf VM2, DNAT auf VM1).
5. Warum hat der Scanner an Tag 4 die Container-IP 172.30.0.10 nicht erreicht?
6. Wir betreiben Greenbone rootless. Was gewinnt man, und wo liegen die Grenzen?
7. Wie hältst du den Feed aktuell, und was ist dabei die Falle? Warum gibt es dafür keinen Knopf in der Oberfläche?
8. Wann würdest du Kubernetes statt Podman/Compose einsetzen?
9. Warum richten wir VM2 mit einem Playbook ein und nicht mit einer Liste von Befehlen? Was passiert mit einer Änderung, die jemand von Hand auf VM2 macht?
10. Du sollst doppelt so viele Netze scannen wie bisher. Welche Möglichkeiten hast du (vertikal, zweiter Scanner, zweite Instanz), und was kostet jede?

### Musterlösung (Trainer)

1. Auf VM1: `ssh-copy-id schulung@192.168.56.20` (der Schlüssel fehlt nach dem Zurücksetzen von VM2) · `cd ~/material/ansible && ansible greenbone -m ping` → `pong` · `ansible-playbook greenbone-podman.yml -K --check --diff` · `ansible-playbook greenbone-podman.yml -K` → `failed=0` (dauert wegen der Images) · erneut `ansible-playbook greenbone-podman.yml -K` → `changed=0`. Auf VM2: `loginctl show-user schulung -p Linger` (yes) · `sysctl net.ipv4.ip_unprivileged_port_start` (443) · `update-crypto-policies --show` (DEFAULT:PQ) · `systemctl --user is-active podman.socket greenbone-compose.service` · `podman compose version` (Provider `/usr/libexec/docker/cli-plugins/docker-compose`). Volle Punkte nur mit Probelauf und Idempotenznachweis. Scheitert der Lauf, zählt auch, wenn der TN den roten Task liest und die Ursache benennt (z. B. `UNREACHABLE` = SSH, `assert` = zu wenig Platz).
2. `podman ps -a --filter label=com.docker.compose.project=greenbone-community-edition --format 'table {{.Names}}\t{{.Status}}'`, Exit 0 = Einmal-Job, Exit ≠ 0 / unhealthy = Problem, oder `container-uebersicht.sh greenbone`
3. `gb exec -u gvmd gvmd gvmd --user=admin --new-password='…'`
4. `podman exec -it <ospd-openvas> bash` → `timeout 3 bash -c '</dev/tcp/192.168.56.10/8080' && echo offen`
5. `sudo iptables -t nat -L DOCKER -n -v | grep 8080` (DNAT … to:172.30.0.10:80) · `sudo iptables -t nat -L POSTROUTING -n -v | grep 172.30` (MASQUERADE 172.30.0.0/24), alternativ `sudo nft list ruleset | grep -E 'dnat|masquerade'`
6. `ssh -L 8443:127.0.0.1:443 schulung@192.168.56.20` → `https://127.0.0.1:8443` → Administration → Feed Status · auf VM2 `openssl s_client -connect 127.0.0.1:443 </dev/null 2>&1 | grep 'Negotiated TLS1.3 group'` → `X25519MLKEM768`, mit `-tls1_2` → `alert protocol version`
7. siehe Hands-on 1/2
8. z. B. Apache-Version: `curl -sI http://192.168.56.10:8080 | grep -i server`, `docker exec ziel-web httpd -v`; Redis: `redis-cli -h 192.168.56.10 ping` → PONG
9. `docker run -d --name pruefung-web -p 127.0.0.1:8888:80 docker.io/library/nginx:1.27-alpine` – lauscht nur auf Loopback von VM1, es gibt kein DNAT für Pakete an 192.168.56.10:8888
10. VM1: `docker ps -a --format 'table …'` · VM2: `podman ps -a …` (Greenbone, Benutzer) und `sudo podman ps -a …` (root, sollte leer sein) bzw. `container-uebersicht.sh`
11. `GMP_PASSWORD='…' bash ~/greenbone/feed-update.sh` (ggf. `FORCE=1`) oder Teil A von Hand. Erklärung: Feed = Container-Images; pull → Daten-Container neu erzeugen (kopieren in Volumes) → ospd-openvas lädt VTs neu → gvmd übernimmt selbst; nicht während „Loading VTs“ neu starten

## Weiterlesen

Öffentliche Quellen zum Vertiefen (DE = Deutsch, EN = Englisch):

- [Red Hat: Security hardening](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html-single/security_hardening/index) (EN): RHEL 9 nach der Installation absichern, passend zum Abschluss: erst härten, dann scannen
- [Greenbone-Handbuch](https://docs.greenbone.net/GSM-Manual/gos-22.04/en/) (EN): Scan-Konfigurationen, Berichte, Übersteuerungen, Zeitpläne. Geschrieben für die kommerzielle Appliance, die Oberfläche ist aber dieselbe
- [gvm-tools](https://greenbone.github.io/gvm-tools/) (EN): `gvm-cli`, `gvm-script`, Automatisierung über GMP
- [CVSS (FIRST)](https://www.first.org/cvss/) (EN): wie die Schweregrade berechnet werden
- [CVE-Programm](https://www.cve.org/) (EN) und [NVD-Eintrag zu CVE-2021-41773](https://nvd.nist.gov/vuln/detail/CVE-2021-41773) (EN): Aufbau eines Schwachstelleneintrags am Beispiel unseres Ziels
- [Redis: Sicherheit](https://redis.io/docs/latest/operate/oss_and_stack/management/security/) (EN): `protected-mode`, Passwort, warum Redis nicht ins offene Netz gehört
- [BSI IT-Grundschutz](https://www.bsi.bund.de/DE/Themen/Unternehmen-und-Organisationen/Standards-und-Zertifizierung/IT-Grundschutz/it-grundschutz_node.html) (DE): Rahmen für Schwachstellen- und Patchmanagement im Unternehmen
- [CIS Docker Benchmark](https://www.cisecurity.org/benchmark/docker) (EN): Härtungsempfehlungen für Container-Hosts, Anschluss für die Zeit nach dem Kurs

## Feedback und Ausblick (16:00)

- Tageslog als persönliches Handbuch durchgehen. Was fehlt noch?
- Weiterführend:
  - **Authentifizierte Scans** (SSH-Zugangsdaten für das Ziel → Local Security Checks, viel genauere Ergebnisse)
  - **Zeitgesteuerte Scans** (Schedules) und **Alerts** (E-Mail bei neuen High-Befunden)
  - **Image-Scanning** in der Pipeline (z. B. Trivy) als Ergänzung zum Netzwerkscan
  - **Kubernetes vertiefen** (Ingress, PersistentVolumes, Helm, OpenShift)
  - Härtung von Containern: rootless, read-only Root-FS, Capabilities reduzieren, signierte Images
  - **Post-Quanten-Kryptografie im eigenen Betrieb:** Inventar der TLS-/SSH-Dienste (Greenbone-Berichte zeigen TLS-Versionen und Verfahren), hybride Verfahren überall dort einschalten, wo die Software es kann, Rückfall nur übergangsweise (Tag 6, Theorie)
- Teilnahmebestätigung

## Aufräumen nach der Schulung

```bash
# VM2 (als schulung, ohne sudo)
systemctl --user disable --now greenbone-feed-update.timer greenbone-compose.service   # Autostart aus
gb down            # Container weg, Daten bleiben
gb down -v         # ⚠️ inkl. Datenbank und Feed (Volumes ~25 GB)
podman compose -p greenbone-test -f ~/greenbone/compose.yaml down -v 2>/dev/null   # falls Instanz 2 aus Hands-on 6c noch existiert
podman image prune -a                            # Images (~9 GB) aus ~/.local/share/containers entfernen
# VM1
cd ~/ziel && docker compose down --rmi local     # verwundbares Ziel entfernen!
```

Das verwundbare Ziel **nicht** dauerhaft laufen lassen.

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

**Merkhilfen** zu den wichtigsten Befehlen: Kapitel „Eselsbrücken – Befehle, die hängen bleiben“.

# Eselsbrücken – Befehle, die hängen bleiben

Befehle vergisst man, Bilder und Sprüche nicht. Die Sammlung ist nach Kurstagen geordnet. **Tipp für den Trainer:** Jeden Morgen in der Wiederholung die Eselsbrücken vom Vortag laut abfragen, nur den Spruch nennen und den TN den Befehl tippen lassen.

---

## Das Grundmuster: Wer gehört zu wem?

| Eselsbrücke | Bedeutung |
|---|---|
| **„Podman spricht Docker, nur ohne Chef.“** | Fast jeder `docker`-Befehl funktioniert mit `podman` statt `docker`. Es gibt nur keinen Daemon (Chef) im Hintergrund, jeder Container ist ein normaler Prozess. |
| **„Docker sortiert nach Schubladen, kubectl nach Tätigkeiten.“** | Docker: erst das Objekt, dann das Verb (`docker container ls`, `docker image ls`, `docker volume ls`, `docker network ls`). kubectl: erst das Verb, dann das Objekt (`kubectl get pods`, `kubectl delete svc web`). |
| **„Jede Schublade hat ein `ls`.“** | `container ls`, `image ls`, `volume ls`, `network ls`: Wer nicht weiß, was da ist, fragt mit `ls`. |
| **„Erst Logs, dann raten.“** | Bei jedem Problem zuerst `logs` lesen. Die Antwort steht fast immer dort. |

---

## Tag 1 – Linux

| Befehl | Eselsbrücke |
|---|---|
| `ls -la` | **„Lange Liste, alle Dateien“**: `-l` lang, `-a` all, auch versteckte Dateien mit Punkt vorne. |
| `cd -` | **„Zurück-Taste der Fernbedienung“**: springt ins vorherige Verzeichnis. |
| `tail -f datei` | **„f wie folgen“**: zeigt neue Zeilen live an. Beenden mit `Strg+C`. |
| `grep -ri text /pfad` | **„grep -ri = greif rein“**: `-r` rekursiv in alle Unterordner, `-i` Groß-/Kleinschreibung ignorieren. |
| `chmod 640 datei` | **„Lesen 4, Schreiben 2, Ausführen 1 – jede Stufe halbiert“**. Die drei Ziffern gelten für **„Ich – meine Gruppe – der Rest der Welt“** (user, group, other). 640 heißt: Ich lese und schreibe, meine Gruppe liest, die Welt darf nichts. 7 = 4+2+1 = alles. |
| `ss -tulpn` | **„Welche Tulpen blühen auf meinem Server?“**: **t**cp, **u**dp, **l**istening, **p**rozess, **n**umerisch. Zeigt, welcher Dienst auf welchem Port lauscht. |
| `systemctl enable --now dienst` | **„enable merkt sich’s, --now macht’s sofort“**: `enable` = beim nächsten Boot starten, `--now` = zusätzlich jetzt starten. |
| `journalctl -u dienst -f` | **„u wie Unit, f wie folgen“**. Und `journalctl -p err -b` = **„Probleme seit dem Boot“**. |
| `firewall-cmd --permanent …` + `--reload` | **„Permanent schreibt ins Buch, Reload liest es vor.“** Ohne `--permanent` ist die Regel nach dem Reload weg, mit `--permanent` gilt sie erst nach dem Reload. |
| `ssh-keygen -t ed25519` + `DEFAULT:PQ` | **„Der Schlüssel öffnet die Tür, der Tunnel muss quantenfest sein.“** Den Schlüssel (ed25519) gibt es nicht in Post-Quanten-Ausführung; quantensicher wird SSH über den Schlüsselaustausch `mlkem768x25519-sha256`, auf RHEL 9 mit `update-crypto-policies --set DEFAULT:PQ`. |
| `getenforce` | **„Enforcing = Polizei greift ein, Permissive = Polizei schreibt nur auf.“** |
| `ls -Z`, `ausearch -m avc` | **„Z wie Zugangsetikett“**: zeigt das SELinux-Label. **AVC** ist der **„Strafzettel“** von SELinux: Dort steht, was verboten wurde. |
| `dnf provides '*/semanage'` | **„Wer liefert’s?“**: findet das Paket, in dem ein Programm steckt. |

---

## Tag 2 – Docker

| Befehl | Eselsbrücke |
|---|---|
| Image vs. Container | **„Image = Backform, Container = Kuchen.“** Aus einer Form backt man beliebig viele Kuchen. Wer einen Kuchen isst (`docker rm`), dem bleibt die Form. |
| `docker run -d --rm -it …` | **„d wie davon“** (im Hintergrund), **„rm = räum mich hinterher weg“**, **„-it = ich will tippen“** (**i**nteraktiv + **T**erminal). |
| `-p 8080:80`, `-v /daten:/data` | **„Links ist draußen, rechts ist drinnen.“** Gilt bei Ports und Volumes gleich: erst der Host, dann der Container. |
| `docker run` vs. `docker exec` | **„run baut ein neues Haus, exec klingelt bei einem bewohnten.“** |
| `docker exec -it name bash` | **„Klingeln und reingehen“**. Gibt es keine `bash`, dann **„sh geht (fast) immer“**. |
| `docker ps -a` | **„a wie alle, auch die Gestorbenen“**: ohne `-a` sieht man nur laufende Container. |
| `docker logs -f --tail 50 name` | **„Die letzten 50, dann live weiter“**. |
| `docker inspect -f '{{.State.Status}}' name` | **„Doppelte Klammern = Schnurrbart“** ({{ }}, Go-Templates heißen auch „Mustache“). Mit dem Schnurrbart holt man **ein Feld** aus dem JSON. |
| Dockerfile-Reihenfolge | **„Was sich selten ändert, kommt nach oben.“** Dann bleibt der Build-Cache gültig und der Build ist schnell. |
| Volume vs. Bind-Mount | **„Volume = Docker verwaltet den Keller. Bind-Mount = ich verleihe meinen eigenen Ordner.“** |
| `:Z` und `:z` | **„Großes Z = ganz meins, kleines z = zusammen.“** `:Z` setzt ein privates SELinux-Label für **einen** Container, `:z` ein geteiltes für **mehrere**. |
| `docker compose up -d` / `down` / `down -v` | **„up = hoch, down = runter, -v = vernichtet die Daten.“** `down -v` löscht auch die Volumes, bei Greenbone also Datenbank und Feed. |
| `docker system prune` | **„prune = Rosen schneiden“**: Was tot ist, fliegt raus. Vorher mit `docker system df` nachsehen, was betroffen ist. |
| `--scale app=3` | **„Viele Köche, eine Tür.“** Drei Instanzen ja, aber nur **einer** bekommt den Host-Port. Vor die Köche gehört ein Kellner (Verteiler), der die Bestellungen verteilt. |
| zustandslos / zustandsbehaftet | **„Kopieren kann man Kassierer, nicht das Kassenbuch.“** Webserver lassen sich vervielfachen, Datenbank und redis nur mit eigenem Buch je Kopie. |

---

## Tag 3 – Kubernetes

| Befehl | Eselsbrücke |
|---|---|
| `get` → `describe` → `logs` → `exec` | **„Gucken, Durchleuchten, Lauschen, Eintreten“ (G-D-L-E)**: Gibt es den Pod? Warum ist er so? Was sagt er? Rein da! |
| `kubectl exec -it pod -- sh` | **„Der Doppelstrich ist die Grenze: links redet kubectl, rechts der Container.“** |
| Pod, Deployment, Service | **„Pod = Wohnung, Deployment = Hausverwaltung, Service = Klingelschild.“** Die Hausverwaltung sorgt dafür, dass immer genug Wohnungen vermietet sind. Das Klingelschild bleibt gleich, auch wenn die Mieter wechseln. |
| ClusterIP / NodePort | **„ClusterIP = Hausflur, nur von drinnen erreichbar. NodePort = Tür nach draußen an jedem Knoten, Nummer 30000–32767.“** |
| `CrashLoopBackOff` | **„Steht auf, fällt hin, wartet jedes Mal länger.“** Ursache im Log des Vorgängers: `kubectl logs pod --previous`. |
| `ImagePullBackOff` | **„Das Paket kommt nicht an.“** Image-Name, Tag oder Registry falsch. |
| `Pending` | **„Wartet auf einen Platz.“** Kein Knoten passt (Ressourcen, Volume, Regeln). Steht in `describe` unter *Events*. |
| `web.default.svc.cluster.local` | **„Adresse von klein nach groß wie ein Brief rückwärts“**: Service → Namespace → `svc` → Cluster. |
| `kubectl apply -f datei.yaml` | **„apply = mach es so.“** Man beschreibt den Soll-Zustand, Kubernetes sorgt dafür. Zweimal anwenden schadet nicht. |
| `-o wide` | **„wide = mehr Spalten“** (IP, Knoten). |

---

## Tag 4 – Netzwerk und NAT

| Thema | Eselsbrücke |
|---|---|
| SNAT / MASQUERADE vs. DNAT | **„S wie Sender, D wie Destination.“** SNAT ändert den Absender (Verkehr geht raus), DNAT ändert das Ziel (Verkehr kommt rein). |
| MASQUERADE | **„Maske auf: Der Container geht mit dem Gesicht des Hosts nach draußen.“** Deshalb sieht das Ziel die IP der VM, nie die Container-IP. |
| Veröffentlichte Ports und firewalld | **„Docker hat einen Generalschlüssel für die Firewall.“** `-p` öffnet den Port an firewalld vorbei. Abhilfe: an `127.0.0.1` binden. |
| `-p 127.0.0.1:443:443` | **„Wer darf klopfen : an welche Tür : wohin drinnen.“** `127.0.0.1` vorne = nur der Host selbst darf klopfen. |
| `localhost` im Container | **„localhost ist immer da, wo ich gerade stehe.“** Im Container ist `127.0.0.1` der Container selbst, nicht der Host. |
| Container-DNS `127.0.0.11` | **„Die Elf ist die Auskunft.“** Docker beantwortet Namen anderer Container. Das klappt nur in **eigenen** Netzen: **„Im Standardnetz kennt keiner keinen.“** |
| Netzwerkmodi | **„bridge = eigenes Zimmer mit Tür, host = WG ohne Wände, none = Einzelzelle.“** |
| `ip_forward = 1` | **„Ohne Weiterleiten ist der Host eine Sackgasse.“** |
| `ssh -L 8443:127.0.0.1:443 vm` | **„L wie lokal: Mein Port 8443 führt zu 127.0.0.1:443, gesehen von der anderen Seite.“** Die Zieladresse liest die VM, nicht mein Laptop. |
| `--internal` | **„Labor hinter Glas.“** Drinnen reden alle miteinander, nach draußen gibt es keinen Weg. Der richtige Ort, um etwas isoliert zu testen. |
| Route statt NAT (`gateway_mode_ipv4=routed`) | **„Wegweiser statt Maske.“** Der Arbeitsplatz bekommt einen Wegweiser (Route) zur VM, die VM leitet weiter, niemand wird maskiert. Durch kommt trotzdem nur, wer eine **veröffentlichte** Tür (`-p 80`) hat. |
| `route add <netz> mask <maske> <gateway>` | **„Wohin – wie groß – über wen.“** |
| `tcpdump -ni any port 8080` | **„n = keine Namen, i = welches Interface“**. `any` = alle Karten auf einmal. |

---

## Tag 5 – Podman

| Thema | Eselsbrücke |
|---|---|
| rootless vs. rootful | **„Zwei Schränke: meiner und der von root.“** `podman ps` und `sudo podman ps` zeigen völlig verschiedene Container. Wer etwas nicht findet, sucht oft im falschen Schrank. |
| Pod | **„Pod = Erbsenschote.“** Die Erbsen (Container) teilen sich Netz und `localhost`. Der Infra-Container ist die Schote selbst. |
| `podman kube generate` / `play` / `down` | **„generate = Foto machen, play = Foto abspielen, down = Foto wegräumen.“** |
| Quadlet | **„`.container`-Datei rein, `daemon-reload`, starten.“** Pfad: `~/.config/containers/systemd/` (rootless) bzw. `/etc/containers/systemd/` (rootful): **„containers im Pfad, systemd am Ende“**. |
| `loginctl enable-linger` | **„linger = verweilen“**: Meine Dienste laufen weiter, auch wenn ich abgemeldet bin. |
| Kurznamen | **„Podman rät nicht gern.“** Immer den vollen Namen schreiben: `docker.io/library/nginx:1.27`. |
| `:Z` unter Podman | Gleich wie bei Docker, nur **standardmäßig scharf**: Podman nutzt SELinux immer, Docker CE erst nach `"selinux-enabled": true`. |

---

## Tag 6 – Greenbone auf Podman

| Thema | Eselsbrücke |
|---|---|
| `podman.socket` + `docker-compose` | **„docker-compose glaubt, mit Docker zu telefonieren. Am Apparat ist aber Podman.“** Rootless ist es der Socket des Benutzers unter `/run/user/1000/podman/`. |
| `gb` | **„gb = die Greenbone-Fernbedienung.“** Ein Alias für den langen `podman compose -p … -f …`-Befehl. |
| Rootless-Betrieb | **„Greenbone wohnt bei schulung zu Hause.“** Alles liegt unter `~` (`~/greenbone`, `~/.local/share/containers`), und **nie** `sudo podman`: Im Schrank von root gibt es diesen Stack nicht. |
| `systemctl --user`, `journalctl --user` | **„--user = meine eigenen Dienste.“** Ohne `--user` fragt man die Dienste des Systems. |
| `loginctl enable-linger` | **„Licht bleibt an, auch wenn ich gehe.“** Ohne Linger stirbt der Stack beim Abmelden und startet nach dem Booten nicht. |
| pasta und rootlessport | **„pasta ist der Postbote.“** Er trägt jedes Paket aus dem Benutzer-Netz hinaus und gibt es unter eigenem Absender auf, darum sieht das Ziel die IP der VM. **rootlessport ist der Pförtner** an der Haustür 443. |
| UID 1001 im Container = 101000 auf dem Host | **„Hunderttausend plus UID minus eins.“** Der Bereich aus `/etc/subuid` beginnt bei 100000 für UID 1, UID 0 ist man selbst. |
| TCP-Alive-Test rootless | **„Der Postbote meldet auch Geisterhäuser.“** Ein SYN an eine nicht vergebene IP beantwortet pasta mit RST. Für Netzbereiche deshalb „ICMP Ping“ als Alive-Test. |
| Diagnose „Container startet nicht“ | **„Laute Bienen rufen Regen“**: **L**ogs → **B**enutzer im Image → **R**echte am Volume → **R**estart-Policy. |
| Wie die Container reden | **„Briefkasten, Telefon, schwarzes Brett“**: Unix-Socket in einem gemeinsamen Volume, Netz mit DNS-Namen, gemeinsame Dateien im Volume. Ausführlich in Tag 6, Abschnitt „Wie die Greenbone-Container miteinander reden“. |
| Post-Quanten: warum jetzt? | **„Heute mitgeschnitten, morgen gelesen.“** (harvest now, decrypt later) Was Jahre geheim bleiben muss, braucht schon heute einen quantensicheren Schlüsselaustausch. |
| Hybrid | **„Gürtel und Hosenträger.“** X25519 **und** ML-KEM: Der Angreifer muss beide knacken. Nie schwächer als bisher. |
| `ssl_protocols TLSv1.3;` + `ssl_ecdh_curve X25519MLKEM768;` | **„Nur noch die neue Tür, nur noch mit dem neuen Schloss.“** TLS 1.3 als einziges Protokoll, der hybride Austausch als einziges Verfahren. |
| Wer ist von außen erreichbar? | **„Nur nginx hat eine Haustür.“** Alle anderen Container haben keinen veröffentlichten Port. |
| Exit-Codes 0 / 137 / 143 | **„0 = fertig, 128 + Signal = abgeschossen.“** 137 = 128 + 9 (SIGKILL, **„neun ist tot“**), 143 = 128 + 15 (SIGTERM, **„fünfzehn fragt höflich“**). Exit 0 ist bei Einmal-Containern wie `gpg-data` normal. |
| Ansible | **„Kochrezept statt Erinnerung.“** Das Playbook ist das Rezept, Ansible der Koch, der es auf jeder VM gleich kocht. |
| Idempotent | **„Zweimal drücken schadet nicht.“** Der zweite Lauf meldet `changed=0`, wenn schon alles stimmt. |
| `--check --diff` | **„Erst gucken, dann kochen.“** |
| `-K` und `become` | **„Groß-K fragt nach dem Schlüssel.“** Das sudo-Passwort für die Tasks mit `become: true`. |
| Handler | **„Der Handler kommt nur, wenn sich was geändert hat.“** Und nur am Ende eines erfolgreichen Plays. |
| Template statt Handänderung | **„Wer auf VM2 von Hand ändert, malt auf eine Tafel, die Ansible beim nächsten Lauf wieder abwischt.“** |
| Feed-Update von Hand | **„Laden, tauschen, Scanner wecken, warten bis er satt ist.“** `pull` → `up -d --no-deps` → `restart ospd-openvas openvasd` → warten auf „Finished loading VTs“. |
| `currently_syncing` | **„Kein Scan, solange gvmd noch frisst.“** |

---

## Tag 7 – Scan und Betrieb

| Thema | Eselsbrücke |
|---|---|
| Reihenfolge in der Oberfläche | **„Wo, wer, wie, los.“** Portliste (wo klopfen) → Ziel (wer) → Aufgabe mit Scan-Konfiguration (wie) → Start (los). |
| Schweregrad (CVSS) | **„Ab 7 brennt’s, ab 4 qualmt’s.“** Hoch ≥ 7,0, Mittel 4,0–6,9, Niedrig < 4,0. |
| QoD (Quality of Detection) | **„Ein Versionsbanner ist ein Indiz, kein Geständnis.“** Die QoD sagt, wie sicher der Scanner ist. |
| Befunde nachprüfen | **„Nachweisen, nicht einbrechen.“** Banner lesen (`curl -sI`), `redis-cli ping`, aber nie eine Lücke ausnutzen. |
| Nach dem Patch | **„Ein Patch ohne Re-Scan ist nur eine Behauptung.“** |
| `gb run --rm --no-deps gvm-tools …` | **„--no-deps = fass die anderen nicht an.“** Sonst startet Compose abhängige Container neu. |
| Feed-Timer | **„Feed um drei, Scan ab vier.“** Der Timer läuft um 03:00, Scan-Zeitpläne frühestens ab 04:00. |
| `down -v` | **„Wer `-v` tippt, fängt von vorne an.“** Datenbank, Berichte und Feed sind weg. |
| Zweiter Scanner | **„Ein Gehirn, mehrere Hände – jede Hand mit eigenem Notizblock.“** Ein gvmd, mehrere `ospd-openvas`, jeder mit eigenem redis und eigenem Socket. |
| `-p greenbone-test` | **„Neuer Nachname, neuer Haushalt.“** Der Projektname ist das Präfix aller Volumes: anderer Name = eigene Datenbank, eigener Feed. Ohne `-p` landet man immer im alten Haushalt. |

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

Siehe die Erwartungswerte direkt in den Tagesdateien (Abschnitte „Erwartetes Ergebnis“) sowie die Musterlösung der Abschlussprüfung in „Tag 7 – Schwachstellenscan, Auswertung, Behebung, Betrieb und Abschluss“, Anhang.

# Anhang: Begleitmaterial

Alle Dateien gibt es auch als Download im Repository: https://github.com/TheBeast85/schulung-container-greenbone/tree/main/material

## Übersicht der Dateien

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

## material/ziel/compose.yaml

```yaml
# Scan-Ziel für die Schulung (Tag 4) – läuft auf VM1 lab-docker
# ACHTUNG: absichtlich verwundbar. Nur im isolierten Labornetz 192.168.56.0/24 betreiben!
name: ziel
services:
  web:
    build:
      context: ./web
      args:
        HTTPD_VERSION: "2.4.49"      # Tag 7: auf eine aktuelle 2.4er-Version ändern -> Re-Scan
    image: localhost/lab-ziel-web:2.4.49
    container_name: ziel-web
    restart: unless-stopped
    ports:
      - "8080:80"                    # Host-Port 8080 -> Container-Port 80 (DNAT)
    networks:
      zielnetz:
        ipv4_address: 172.30.0.10
    labels:
      kurs.rolle: scan-ziel

  redis:
    # Redis 5 ohne Passwort und ohne protected-mode: klassischer Befund in Scans
    image: docker.io/library/redis:5.0.14
    container_name: ziel-redis
    restart: unless-stopped
    command: ["redis-server", "--protected-mode", "no"]
    ports:
      - "6379:6379"
    networks:
      zielnetz:
        ipv4_address: 172.30.0.11
    labels:
      kurs.rolle: scan-ziel

networks:
  zielnetz:
    name: zielnetz
    driver: bridge
    ipam:
      config:
        - subnet: 172.30.0.0/24
          gateway: 172.30.0.1
```

## material/ziel/compose.patch.yaml

```yaml
# Tag 7: "Patch" für das Scan-Ziel – als Override über compose.yaml legen:
#   docker compose -f compose.yaml -f compose.patch.yaml up -d --build
# Zurück zum verwundbaren Stand (--renew-anon-volumes: Redis 5 kann die Daten von Redis 7.4
# im anonymen /data-Volume nicht lesen und startet sonst nicht):
#   docker compose -f compose.yaml up -d --build --force-recreate --renew-anon-volumes
services:
  web:
    build:
      args:
        HTTPD_VERSION: "2.4"          # aktuelle 2.4.x-Version
        SERVER_TOKENS: "Prod"         # nur noch "Server: Apache"
        SERVER_SIGNATURE: "Off"
    image: localhost/lab-ziel-web:2.4-gepatcht

  redis:
    image: docker.io/library/redis:7.4
    # Passwort verlangen, protected-mode wieder an
    command: ["redis-server", "--requirepass", "Labor-Redis-2026!", "--protected-mode", "yes"]
```

## material/ziel/web/Dockerfile

```text
# ABSICHTLICH VERALTETES SCHULUNGSZIEL – NUR IM ISOLIERTEN LABORNETZ BETREIBEN!
# Apache httpd 2.4.49 enthält bekannte Schwachstellen (u. a. CVE-2021-41773, CVE-2021-42013).
# Greenbone erkennt die Version und meldet die zugehörigen CVEs.
ARG HTTPD_VERSION=2.4.49
FROM docker.io/library/httpd:${HTTPD_VERSION}

LABEL kurs.rolle="scan-ziel" kurs.warnung="absichtlich veraltet"

# Fehlkonfiguration: Server verrät exakte Version (Information Disclosure, eigener Befund im Scan)
# Behebung an Tag 7: SERVER_TOKENS=Prod, SERVER_SIGNATURE=Off
ARG SERVER_TOKENS=Full
ARG SERVER_SIGNATURE=On
RUN echo "ServerTokens ${SERVER_TOKENS}"       >> /usr/local/apache2/conf/httpd.conf \
 && echo "ServerSignature ${SERVER_SIGNATURE}" >> /usr/local/apache2/conf/httpd.conf

COPY index.html /usr/local/apache2/htdocs/index.html
```

## material/ziel/web/index.html

```xml
<!doctype html>
<html lang="de"><head><meta charset="utf-8"><title>Labor-Ziel</title></head>
<body>
<h1>Schulungs-Scan-Ziel</h1>
<p>Dieser Webserver ist absichtlich verwundbar und darf nur im isolierten Labornetz laufen.</p>
</body></html>
```

## material/compose-demo/compose.yaml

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

## material/skalieren/compose.yaml

```yaml
# Skalieren mit Compose (Tag 2, Hands-on 6b)
#   docker compose up -d --scale app=3
name: skalieren
services:
  app:
    # Kleiner Webdienst, der in jeder Antwort seinen eigenen Hostnamen nennt.
    # So sieht man, WELCHE Instanz geantwortet hat.
    image: docker.io/traefik/whoami:v1.10
    # Bewusst KEIN "ports:" – ein fester Host-Port kann nur von EINER Instanz belegt
    # werden. Von außen kommt man über den Verteiler "lb" herein.
    labels:
      kurs.tag: "2"
  lb:
    # Lastverteiler: nimmt Anfragen auf Port 8095 an und reicht sie reihum an die
    # Instanzen von "app" weiter (Konfiguration in nginx.conf).
    image: docker.io/library/nginx:1.27-alpine
    ports:
      - "8095:80"
    volumes:
      - ./nginx.conf:/etc/nginx/conf.d/default.conf:ro,Z
    depends_on:
      - app
    labels:
      kurs.tag: "2"
  werkzeug:
    image: docker.io/library/alpine:3.20
    command: ["sleep", "infinity"]
```

## material/skalieren/nginx.conf

```text
# Lastverteiler für den Dienst "app" (siehe compose.yaml)
server {
    listen 80;

    # Den Namen "app" bei JEDER Anfrage neu beim Container-DNS nachschlagen
    # (höchstens 5 s merken). So sieht nginx neue Instanzen nach einem
    # "--scale", ohne neu gestartet zu werden.
    # 127.0.0.11 = DNS von Docker. Unter Podman: IP des Netz-Gateways, siehe Tag 5.
    resolver 127.0.0.11 valid=5s ipv6=off;
    set $ziel http://app:80;

    location / {
        proxy_pass $ziel;            # liefert DNS mehrere IPs, verteilt nginx die Anfragen darauf
    }
}
```

## material/k8s/01-pod.yaml

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: werkzeug
  labels:
    app: werkzeug
spec:
  containers:
    - name: shell
      image: docker.io/library/alpine:3.20
      command: ["sleep", "infinity"]
```

## material/k8s/02-pod-zwei-container.yaml

```yaml
# Zwei Container in einem Pod teilen sich Netzwerk-Namespace (IP, localhost)
apiVersion: v1
kind: Pod
metadata:
  name: duo
  labels:
    app: duo
spec:
  containers:
    - name: web
      image: docker.io/library/nginx:1.27-alpine
      ports:
        - containerPort: 80
    - name: helfer
      image: docker.io/library/alpine:3.20
      command: ["sleep", "infinity"]
```

## material/k8s/03-deployment.yaml

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  labels: { app: web }
spec:
  replicas: 3
  selector:
    matchLabels: { app: web }
  template:
    metadata:
      labels: { app: web }
    spec:
      containers:
        - name: nginx
          image: docker.io/library/nginx:1.26
          ports:
            - containerPort: 80
          resources:
            requests: { cpu: 50m, memory: 32Mi }
            limits:   { cpu: 200m, memory: 128Mi }
          readinessProbe:
            httpGet: { path: /, port: 80 }
```

## material/k8s/04-service.yaml

```yaml
# Interner Service (nur im Cluster erreichbar)
apiVersion: v1
kind: Service
metadata:
  name: web-intern
spec:
  type: ClusterIP
  selector: { app: web }
  ports:
    - port: 80
      targetPort: 80
---
# Von außen erreichbar über <Node-IP>:30080 (DNAT auf einen der Pods)
apiVersion: v1
kind: Service
metadata:
  name: web-extern
spec:
  type: NodePort
  selector: { app: web }
  ports:
    - port: 80
      targetPort: 80
      nodePort: 30080
```

## material/k8s/05-configmap-secret.yaml

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: lab-config
data:
  BEGRUESSUNG: "Hallo aus der ConfigMap"
---
apiVersion: v1
kind: Secret
metadata:
  name: lab-secret
type: Opaque
stringData:
  passwort: "Labor-Passwort-123"
---
apiVersion: v1
kind: Pod
metadata:
  name: konfig-demo
spec:
  containers:
    - name: shell
      image: docker.io/library/alpine:3.20
      command: ["sleep", "infinity"]
      envFrom:
        - configMapRef:
            name: lab-config
      volumeMounts:
        - name: geheim
          mountPath: /etc/geheim
          readOnly: true
  volumes:
    - name: geheim
      secret:
        secretName: lab-secret
```

## material/k8s/06-kaputt.yaml

```yaml
# Fehlersuche-Parcours: drei absichtlich fehlerhafte Pods.
# Aufgabe: Ursache finden, Datei korrigieren, erneut "kubectl apply -f 06-kaputt.yaml"
# (Pods vorher löschen: kubectl delete pod --all -n parcours)
apiVersion: v1
kind: Namespace
metadata:
  name: parcours
---
apiVersion: v1
kind: Pod
metadata:
  name: kaputt-1
  namespace: parcours
spec:
  containers:
    - name: web
      image: docker.io/library/ngnix:1.27
---
apiVersion: v1
kind: Pod
metadata:
  name: kaputt-2
  namespace: parcours
spec:
  containers:
    - name: app
      image: docker.io/library/alpine:3.20
      command: ["sh", "-c", "echo 'Konfiguration /etc/app.conf fehlt'; exit 1"]
---
apiVersion: v1
kind: Pod
metadata:
  name: kaputt-3
  namespace: parcours
spec:
  containers:
    - name: fresser
      image: docker.io/library/python:3.12-alpine
      command: ["python", "-c", "x = bytearray(200*1024*1024); import time; time.sleep(3600)"]
      resources:
        limits:
          memory: 64Mi
```

## material/podman/kursweb.container

```text
# Quadlet-Datei: nach ~/.config/containers/systemd/ (rootless) bzw.
# /etc/containers/systemd/ (rootful) kopieren, dann: systemctl [--user] daemon-reload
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

## material/greenbone/feed-update.sh

```bash
#!/usr/bin/env bash
# feed-update.sh – Greenbone-Community-Feed aktualisieren (Podman rootless oder Docker)
#
# Aufruf:  GMP_PASSWORD='…' bash feed-update.sh [podman|docker] [compose-datei]
#   Standard: podman, ~/greenbone/compose.yaml
#   Als der Benutzer starten, dem der Stack gehört (rootless: OHNE sudo).
#   GMP_PASSWORD (optional): Admin-Passwort. Dann zeigt das Skript die Feed-Versionen
#   vorher/nachher und wartet, bis gvmd alle Feeds übernommen hat.
#   FORCE=1: Daten-Container auch dann neu starten, wenn es keine neuen Images gibt.
#
# Ablauf:
#   1. Daten-Images neu ziehen (der Feed wird als Container-Images ausgeliefert)
#   2. Warten, falls ospd-openvas gerade VTs lädt (sonst beginnt das Laden von vorn)
#   3. Geänderte Daten-Container neu erzeugen -> sie kopieren den Feed in die Volumes
#   4. ospd-openvas (und ggf. ospd-openvas-2) und openvasd neu starten, wenn sich VTs/Notus geändert haben
#   5. Auf "Finished loading VTs" warten; gvmd übernimmt die Daten danach selbst

set -uo pipefail

ENGINE="${1:-podman}"
FILE="${2:-$HOME/greenbone/compose.yaml}"
P=greenbone-community-edition
DATA=(vulnerability-tests notus-data scap-data cert-bund-data dfn-cert-data data-objects report-formats gpg-data)

schritt() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }
info()    { printf '    %s\n' "$*"; }
fehler()  { printf '\033[31mFEHLER: %s\033[0m\n' "$*" >&2; exit 1; }

FILES=(-f "$FILE")
TLSPQ="$(dirname "$FILE")/compose.tls-pq.yaml"   # Ergänzung aus Tag 6, wird mitgenommen, falls vorhanden
[[ -f "$TLSPQ" ]] && FILES+=(-f "$TLSPQ")
SCANNER2="$(dirname "$FILE")/compose.scanner2.yaml"   # zweiter Scanner aus Tag 7, falls vorhanden
SCANNER=(ospd-openvas)
if [[ -f "$SCANNER2" ]]; then FILES+=(-f "$SCANNER2"); SCANNER+=(ospd-openvas-2); fi

compose() { "$ENGINE" compose -p "$P" "${FILES[@]}" "$@" 2> >(grep -v -e 'Executing external compose provider' -e '^\s*$' >&2); }
cid()     { compose ps -a -q "$1" 2>/dev/null | head -1; }
strip()   { sed 's/^sha256://'; }
ctr_img() { "$ENGINE" inspect --format '{{.Image}}' "$1" 2>/dev/null | strip; }            # Image-ID des Containers
ctr_ref() { "$ENGINE" inspect --format '{{.Config.Image}}' "$1" 2>/dev/null; }             # Image-Name des Containers
img_id()  { "$ENGINE" image inspect --format '{{.Id}}' "$1" 2>/dev/null | strip; }         # aktuelle ID zu einem Namen

gmp() {   # gmp '<get_feeds/>'
  [[ -n "${GMP_PASSWORD:-}" ]] || return 1
  compose run --rm --no-deps -T gvm-tools gvm-cli --gmp-username "${GMP_USER:-admin}" \
    --gmp-password "$GMP_PASSWORD" socket --xml "$1" 2>/dev/null
}

feeds_anzeigen() {
  local xml
  xml=$(gmp '<get_feeds/>') || { info "(GMP_PASSWORD nicht gesetzt – Feed-Versionen siehe Oberfläche: Administration → Feed Status)"; return; }
  echo "$xml" | sed 's/<feed>/\n<feed>/g' | grep '^<feed>' | while read -r f; do
    typ=$(grep -oE '<type>[^<]+' <<<"$f" | cut -d'>' -f2)
    ver=$(grep -oE '<version>[^<]+' <<<"$f" | cut -d'>' -f2)
    sync=$(grep -q '<currently_syncing>' <<<"$f" && echo "  (wird gerade übernommen)")
    printf '    %-10s %s%s\n' "$typ" "$ver" "$sync"
  done
}

feeds_syncen() { grep -q '<currently_syncing>' <<<"$(gmp '<get_feeds/>')"; }

ospd_laedt() {   # true, wenn bei einem der Scanner die letzte Lade-Meldung "Loading VTs" ist
  local s c
  for s in "${SCANNER[@]}"; do
    c=$(cid "$s"); [[ -n "$c" ]] || continue
    grep -q 'Loading VTs' <<<"$("$ENGINE" logs "$c" 2>&1 | grep -E 'Loading VTs|Finished loading VTs|VTs were up to date' | tail -1)" && return 0
  done
  return 1
}

warte() {   # warte <max-sekunden> <beschreibung> <bedingung …>  (wartet, solange Bedingung wahr)
  local max=$1 text=$2; shift 2
  local t=0
  while "$@"; do
    (( t >= max )) && fehler "Zeitüberschreitung: $text"
    (( t % 60 == 0 )) && info "warte: $text … (${t}s)"
    sleep 10; t=$((t + 10))
  done
}

# --- Vorprüfungen ---------------------------------------------------------------
[[ -f "$FILE" ]] || fehler "Compose-Datei $FILE nicht gefunden."
[[ -n "$(compose ps -q gvmd 2>/dev/null)" && -n "$(compose ps -q ospd-openvas 2>/dev/null)" ]] || fehler "Stack läuft nicht (gvmd/ospd-openvas fehlen). Erst: $ENGINE compose … up -d – oder falscher Benutzer: Ein rootless-Stack ist nur für seinen Besitzer sichtbar (ohne sudo starten)."

schritt "Feed-Stand vorher"
feeds_anzeigen

# --- 1. Images ziehen -----------------------------------------------------------
schritt "1/5 Neue Feed-Images ziehen"
declare -A ALT REF
for s in "${DATA[@]}"; do
  c=$(cid "$s"); ALT[$s]=$(ctr_img "$c"); REF[$s]=$(ctr_ref "$c")
done
compose pull --quiet "${DATA[@]}" 2>/dev/null || fehler "Pull fehlgeschlagen (Internet/Proxy/Registry prüfen) – einfach erneut starten."

GEAENDERT=()
for s in "${DATA[@]}"; do
  neu=$(img_id "${REF[$s]}")
  if [[ -z "${ALT[$s]}" || "$neu" != "${ALT[$s]}" ]]; then
    GEAENDERT+=("$s"); info "neu:      $s"
  else
    info "aktuell:  $s"
  fi
done

if [[ ${#GEAENDERT[@]} -eq 0 && "${FORCE:-0}" != 1 ]]; then
  schritt "Keine neuen Feed-Daten – nichts zu tun (FORCE=1 erzwingt den Neustart)."
  exit 0
fi
[[ "${FORCE:-0}" == 1 ]] && GEAENDERT=("${DATA[@]}")

# --- 2. Nicht in einen laufenden Ladevorgang hinein starten ----------------------
schritt "2/5 Prüfen, ob ospd-openvas gerade VTs lädt"
warte 3600 "ospd-openvas lädt noch VTs" ospd_laedt
if [[ -n "${GMP_PASSWORD:-}" ]]; then
  warte 3600 "gvmd übernimmt noch einen Feed" feeds_syncen
fi
info "frei"

# --- 3. Daten-Container neu erzeugen --------------------------------------------
schritt "3/5 Daten-Container neu erzeugen: ${GEAENDERT[*]}"
compose up -d --no-deps --force-recreate "${GEAENDERT[@]}" || fehler "up fehlgeschlagen"
for s in "${GEAENDERT[@]}"; do
  [[ "$s" == gpg-data ]] && continue          # Einmal-Job ohne Healthcheck
  c=$(cid "$s")
  warte 900 "$s kopiert Daten" bash -c "[[ \"\$($ENGINE inspect --format '{{.State.Health.Status}}' $c 2>/dev/null)\" != healthy ]]"
  info "$s: healthy"
done

# --- 4. Scanner neu starten, wenn VTs/Notus neu sind ----------------------------
if grep -qxE 'vulnerability-tests|notus-data|gpg-data' < <(printf '%s\n' "${GEAENDERT[@]}"); then
  schritt "4/5 Scanner neu starten (neue VTs/Notus-Daten)"
  START=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  compose restart "${SCANNER[@]}" openvasd
  schritt "5/5 Warten, bis ${SCANNER[*]} die VTs geladen haben (einige Minuten)"
  for s in "${SCANNER[@]}"; do
    c=$(cid "$s")
    warte 3600 "Laden der VTs ($s)" bash -c "! $ENGINE logs --since $START $c 2>&1 | grep -qE 'Finished loading VTs|VTs were up to date'"
    "$ENGINE" logs --since "$START" "$c" 2>&1 | grep -E 'Finished loading VTs|VTs were up to date' | tail -1 | sed "s/^/    $s: /"
  done
else
  schritt "4/5 Scanner-Neustart nicht nötig (nur SCAP/CERT/Datenobjekte geändert)"
  schritt "5/5 –"
fi

# --- Abschluss ------------------------------------------------------------------
if [[ -n "${GMP_PASSWORD:-}" ]]; then
  schritt "Warten, bis gvmd alle Feeds übernommen hat (SCAP kann 10–30 min dauern)"
  sleep 30
  warte 5400 "gvmd übernimmt die Feeds" feeds_syncen
fi
schritt "Feed-Stand nachher"
feeds_anzeigen
echo
info "Kontrolle in der Oberfläche: Administration → Feed Status (alle Einträge 'Current')."
info "Während gvmd Feeds übernimmt, keine Scans starten und ospd-openvas nicht neu starten."
```

## material/greenbone/gb-status.sh

```bash
#!/usr/bin/env bash
# gb-status.sh – Kurzstatus des Greenbone-Stacks (Docker oder rootless Podman)
# Aufruf: bash gb-status.sh docker   |   bash gb-status.sh podman   (ohne sudo)
ENGINE="${1:-podman}"
P=greenbone-community-edition

echo "== Container (ohne erfolgreich beendete Einmal-Jobs)"
$ENGINE ps -a --filter "label=com.docker.compose.project=$P" --format '{{.Names}}\t{{.Status}}' \
  | grep -v 'Exited (0)' | sed "s/^${P}[-_]//" | sort | column -t -s $'\t'

echo; echo "== Probleme"
$ENGINE ps -a --filter "label=com.docker.compose.project=$P" --format '{{.Names}} {{.Status}}' \
  | grep -E 'Exited \([1-9]|unhealthy|Restarting|Created' || echo "keine"

# Nur Scanner 1: "…-ospd-openvas-1" (Docker) bzw. "…_ospd-openvas_1"; ein zweiter Scanner (Tag 7) heißt "…-ospd-openvas-2-1"
ospd=$($ENGINE ps --filter "label=com.docker.compose.project=$P" --format '{{.Names}}' | grep -E '[-_]ospd-openvas[-_][0-9]+$' | head -1)
gvmd=$($ENGINE ps --filter "label=com.docker.compose.project=$P" --format '{{.Names}}' | grep -- '[-_]gvmd[-_]')

echo; echo "== Scanner (ospd-openvas): letzter VT-Ladevorgang"
[ -n "$ospd" ] && $ENGINE logs "$ospd" 2>&1 | grep -E 'Loading VTs|Finished loading VTs' | tail -1

ospd2=$($ENGINE ps --filter "label=com.docker.compose.project=$P" --format '{{.Names}}' | grep -E '[-_]ospd-openvas-2[-_][0-9]+$' | head -1)
if [ -n "$ospd2" ]; then
  echo; echo "== Zweiter Scanner (ospd-openvas-2): letzter VT-Ladevorgang"
  $ENGINE logs "$ospd2" 2>&1 | grep -E 'Loading VTs|Finished loading VTs' | tail -1
fi

echo; echo "== gvmd: letzte Feed-Meldungen"
[ -n "$gvmd" ] && $ENGINE logs "$gvmd" 2>&1 | grep -iE 'sync_|update|SCAP|CERT|nvt' | tail -4

echo; echo "== RAM-Verbrauch (Top 5)"
$ENGINE stats --no-stream --format '{{.Name}}\t{{.MemUsage}}' 2>/dev/null | grep "$P" \
  | sed "s/^${P}[-_]//" | sort -t$'\t' -k2 -h -r | head -5 | column -t -s $'\t'

echo; echo "Feed vollständig? → Weboberfläche: Administration → Feed Status (alles 'Current')"
```

## material/greenbone/greenbone-feed-update.service

```text
# Feed-Update als systemd-BENUTZERdienst (Tag 7, Bonus). Installation siehe greenbone-feed-update.timer
[Unit]
Description=Greenbone Community Feed aktualisieren
Requires=podman.socket
After=podman.socket

[Service]
Type=oneshot
# Optional: Admin-Passwort für Versionsanzeige/Warten auf gvmd (Datei nur für den Besitzer lesbar!)
EnvironmentFile=-%h/.config/greenbone/feed-update.env
ExecStart=/usr/bin/bash %h/greenbone/feed-update.sh podman %h/greenbone/compose.yaml
TimeoutStartSec=4h
```

## material/greenbone/greenbone-feed-update.timer

```text
# Tägliches Feed-Update, jeden Tag um 03:00 (Tag 7, Bonus)
# Voraussetzung (einmalig, als Admin): sudo loginctl enable-linger schulung
# Installation (als Benutzer, ohne sudo):
#   cp feed-update.sh ~/greenbone/
#   mkdir -p ~/.config/systemd/user ~/.config/greenbone
#   cp greenbone-feed-update.service greenbone-feed-update.timer ~/.config/systemd/user/
#   echo "GMP_PASSWORD='…'" > ~/.config/greenbone/feed-update.env
#   chmod 600 ~/.config/greenbone/feed-update.env
#   systemctl --user daemon-reload
#   systemctl --user enable --now greenbone-feed-update.timer
#   systemctl --user list-timers greenbone-feed-update.timer
#   journalctl --user -u greenbone-feed-update.service      (Protokoll des letzten Laufs)
[Unit]
Description=Tägliches Greenbone-Feed-Update (03:00)

[Timer]
OnCalendar=*-*-* 03:00:00
Persistent=true

[Install]
WantedBy=timers.target
```

## material/greenbone/compose.scanner2.yaml

```yaml
# Zweiter OpenVAS-Scanner am selben gvmd (Tag 7, Hands-on 6)
#
# Ergänzung zur offiziellen compose.yaml, wird mit einem weiteren -f eingebunden:
#   podman compose -p greenbone-community-edition -f compose.yaml -f compose.tls-pq.yaml \
#                  -f compose.scanner2.yaml up -d
#
# Warum nicht einfach "--scale ospd-openvas=2"? Beide Kopien würden denselben Socket
# /run/ospd/ospd-openvas.sock und denselben redis benutzen und sich gegenseitig stören.
# Ein zweiter Scanner braucht deshalb:
#   * einen EIGENEN redis (dort liegen die geladenen VTs und die Daten laufender Scans),
#   * einen EIGENEN Socket-Namen und eine eigene PID-Datei im gemeinsamen Socket-Volume,
#     damit gvmd ihn findet, ohne dass an gvmd etwas geändert werden muss.
# Alles andere (Feed-Daten, openvas.conf, openvasd für Notus) teilt er mit Scanner 1.

services:
  redis-server-2:
    image: registry.community.greenbone.net/community/redis-server
    deploy:
      restart_policy:
        condition: any
    volumes:
      - redis2_socket_vol:/run/redis/          # eigener Briefkasten für den eigenen redis

  ospd-openvas-2:
    image: registry.community.greenbone.net/community/ospd-openvas:stable
    deploy:
      restart_policy:
        condition: any
    hostname: ospd-openvas-2.local
    cap_add:
      - NET_ADMIN
      - NET_RAW
    security_opt:
      - seccomp=unconfined
      - apparmor=unconfined
    command:
      [
        "ospd-openvas",
        "-f",
        "--config",
        "/etc/gvm/ospd-openvas.conf",
        "--notus-feed-dir",
        "/var/lib/notus/advisories",
        "-m",
        "666",
        "--unix-socket",                        # anderer Socket-Name als Scanner 1 …
        "/run/ospd/ospd-openvas-2.sock",
        "--pid-file",                           # … und eine eigene PID-Datei
        "/run/ospd/ospd-openvas-2.pid",
        "--lock-file-dir",                      # Sperrdateien nicht mit Scanner 1 teilen
        "/var/lib/openvas",
      ]
    volumes:
      - gpg_data_vol:/etc/openvas/gnupg
      - vt_data_vol:/var/lib/openvas/plugins
      - notus_data_vol:/var/lib/notus
      - ospd_openvas_socket_vol:/run/ospd      # gemeinsam mit gvmd: dort liegt der neue Socket
      - redis2_socket_vol:/run/redis/          # NICHT redis_socket_vol von Scanner 1
      - openvas_data_vol:/etc/openvas/
      - openvas_log_data_vol:/var/log/openvas
    depends_on:
      redis-server-2:
        condition: service_started
      gpg-data:
        condition: service_completed_successfully
      configure-openvas:
        condition: service_completed_successfully
      vulnerability-tests:
        condition: service_healthy
      notus-data:
        condition: service_healthy

volumes:
  redis2_socket_vol:
```

## material/greenbone/compose.instanz2.yaml

```yaml
# Zweite, komplett getrennte Greenbone-Instanz auf derselben VM (Tag 7, Hands-on 6c)
#
# Wird mit einem ANDEREN Projektnamen gestartet. Der Projektname ist das Präfix aller
# Container, Netze und Volumes – dadurch bekommt die zweite Instanz eigene Datenbank,
# eigenen Feed und eigene Benutzer:
#   cd ~/greenbone
#   podman compose -p greenbone-test -f compose.yaml -f compose.tls-pq.yaml \
#                  -f compose.instanz2.yaml up -d
#
# Einziger Konflikt zwischen zwei Instanzen: die veröffentlichten Ports auf dem Host.
# Instanz 1 belegt 127.0.0.1:443 und 127.0.0.1:9392. Instanz 2 bekommt 127.0.0.1:8444.
# "!override" ersetzt die Port-Liste aus compose.yaml, statt sie zu ergänzen.
services:
  nginx:
    ports: !override
      - 127.0.0.1:8444:443
```

## material/ansible/inventory.ini

```text
# Inventar: Welche Maschinen verwaltet Ansible, und wie erreicht es sie?
# Gruppe [greenbone] = die Maschinen, auf denen das Playbook greenbone-podman.yml läuft.
[greenbone]
lab-podman ansible_host=192.168.56.20 ansible_user=schulung
```

## material/ansible/ansible.cfg

```text
# Wird gelesen, wenn ansible/ansible-playbook in diesem Verzeichnis aufgerufen wird.
[defaults]
inventory = inventory.ini
interpreter_python = auto_silent
```

## material/ansible/greenbone-podman.yml

```yaml
# greenbone-podman.yml – Greenbone Community Edition rootless auf Podman einrichten (Tag 6)
#
# Läuft auf VM1 (Steuerknoten) und richtet VM2 (lab-podman) über SSH ein:
#   cd ~/material/ansible
#   ansible-playbook greenbone-podman.yml -K               # -K: fragt das sudo-Passwort von schulung auf VM2
#   ansible-playbook greenbone-podman.yml -K --check --diff  # zweiter Lauf: zeigt nur, was sich ändern WÜRDE
#
# Einzelne Variablen für einen Lauf überschreiben (Beispiel Aufgabe 6.1, klassischer Rückfall):
#   ansible-playbook greenbone-podman.yml -K -e gb_tls_groups=X25519MLKEM768:X25519
#
# Zweiten OpenVAS-Scanner dazunehmen (Tag 7, Hands-on 6) – dauerhaft: gb_scanner2 unten auf true setzen:
#   ansible-playbook greenbone-podman.yml --tags benutzer -e gb_scanner2=true
#
# Aufbau:
#   Play 1  „Admin-Teil“     become: true   – Pakete, Linger, Port 443, Kryptorichtlinie, Prüfungen
#   Play 2  „Benutzer-Teil“  become: false  – alles im Home von schulung, ohne sudo: Socket, Compose-Dateien,
#                                             Autostart-Dienst, Images, Stack starten
#
# Nur ansible-core nötig (Module aus ansible.builtin), keine zusätzlichen Collections.

- name: Admin-Teil – einmalige Vorbereitung mit root-Rechten
  hosts: greenbone
  become: true
  tags: admin
  force_handlers: true                 # sshd auch dann neu starten, wenn eine spätere Aufgabe scheitert

  vars:
    gb_user: "{{ ansible_user }}"
    gb_https_port: 443                 # nginx im Greenbone-Stack lauscht im Container und auf dem Host auf 443
    gb_crypto_policy: "DEFAULT:PQ"     # hybride Post-Quanten-Verfahren systemweit (curl, openssl, sshd)
    gb_min_free_gb: 60                 # Images + Feed + Datenbank landen rootless unter /home

  tasks:
    - name: Paketquelle von Docker (nur für das Compose-Plugin, KEINE Docker-Engine)
      ansible.builtin.yum_repository:
        name: docker-ce-stable
        description: Docker CE Stable - $basearch
        baseurl: https://download.docker.com/linux/rhel/$releasever/$basearch/stable
        gpgcheck: true
        gpgkey: https://download.docker.com/linux/rhel/gpg
        file: docker-ce

    - name: Compose-Plugin installieren
      ansible.builtin.dnf:
        name: docker-compose-plugin
        state: present

    - name: Docker-Engine darf NICHT installiert sein (Konflikt mit Podman)
      ansible.builtin.dnf:
        name: docker-ce
        state: absent

    - name: Linger – Benutzerdienste laufen ohne Anmeldung und nach dem Booten
      ansible.builtin.command: loginctl enable-linger {{ gb_user }}
      args:
        creates: /var/lib/systemd/linger/{{ gb_user }}

    - name: Benutzer dürfen Ports ab {{ gb_https_port }} öffnen – dauerhaft (gilt nach jedem Booten)
      ansible.builtin.copy:
        dest: /etc/sysctl.d/90-greenbone-rootless.conf
        content: "net.ipv4.ip_unprivileged_port_start={{ gb_https_port }}\n"
        owner: root
        group: root
        mode: "0644"
      when: gb_https_port | int < 1024

    # Bewusst kein Handler: Bricht ein Lauf nach dem Kopieren ab, wäre die Datei beim nächsten Lauf
    # schon da („ok“), der Handler würde nie ausgelöst und der Wert erst nach einem Neustart gelten.
    # Darum: Ist-Wert lesen und nur bei Abweichung setzen (zustandsbasiert statt ereignisbasiert).
    - name: Aktuellen Wert von net.ipv4.ip_unprivileged_port_start lesen
      ansible.builtin.command: sysctl -n net.ipv4.ip_unprivileged_port_start
      register: unpriv_port
      changed_when: false
      check_mode: false

    - name: … und sofort setzen, ohne Neustart
      ansible.builtin.command: sysctl -w net.ipv4.ip_unprivileged_port_start={{ gb_https_port }}
      when: gb_https_port | int < 1024 and unpriv_port.stdout | int > gb_https_port | int

    - name: UID-Bereich für den Benutzer in /etc/subuid und /etc/subgid vorhanden?
      ansible.builtin.command: grep -q "^{{ gb_user }}:" /etc/subuid /etc/subgid
      changed_when: false
      check_mode: false

    - name: Freien Platz unter /home ermitteln (dasselbe df wie von Hand)
      ansible.builtin.command: df --output=avail -BG /home
      register: home_free
      changed_when: false
      check_mode: false

    - name: Genug Platz unter /home und genug CPU/RAM?
      vars:
        free_gb: "{{ home_free.stdout_lines[-1] | trim | regex_replace('G$', '') | int }}"
      ansible.builtin.assert:
        that:
          - free_gb | int >= gb_min_free_gb
          - ansible_facts.processor_vcpus >= 4
          - ansible_facts.memtotal_mb >= 7000
        fail_msg: >-
          Zu wenig Ressourcen: {{ free_gb }} GB frei unter /home (mind. {{ gb_min_free_gb }}),
          {{ ansible_facts.processor_vcpus }} vCPU (mind. 4), {{ ansible_facts.memtotal_mb }} MB RAM (mind. 8 GB).
        success_msg: >-
          {{ free_gb }} GB frei unter /home, {{ ansible_facts.processor_vcpus }} vCPU, {{ ansible_facts.memtotal_mb }} MB RAM

    - name: Aktuelle Kryptorichtlinie lesen
      ansible.builtin.command: update-crypto-policies --show
      register: crypto_policy
      changed_when: false
      check_mode: false

    - name: Kryptorichtlinie {{ gb_crypto_policy }} setzen
      ansible.builtin.command: update-crypto-policies --set {{ gb_crypto_policy }}
      when: crypto_policy.stdout != gb_crypto_policy
      notify: sshd neu starten

  handlers:
    - name: sshd neu starten          # bestehende SSH-Verbindungen (auch die von Ansible) bleiben bestehen
      ansible.builtin.systemd:
        name: sshd
        state: restarted

- name: Benutzer-Teil – Greenbone rootless als schulung, ohne sudo
  hosts: greenbone
  become: false
  tags: benutzer

  vars:
    # ── Die Eigenschaften des Stacks. Hier wird geändert, nicht in den Dateien auf VM2. ──
    gb_user: "{{ ansible_user }}"
    gb_project: greenbone-community-edition                  # Compose-Projekt = Präfix aller Container und Volumes
    gb_dir: "{{ ansible_facts.user_dir }}/greenbone"          # /home/schulung/greenbone
    gb_compose_url: https://greenbone.github.io/docs/latest/_static/compose.yaml
    gb_tls_protocols: "TLSv1.3"                              # nur TLS 1.3
    gb_tls_groups: "X25519MLKEM768"                          # nur hybrider Post-Quanten-Schlüsselaustausch
    gb_autostart: true                                       # Benutzerdienst beim Booten starten
    gb_scanner2: false                                       # zweiter OpenVAS-Scanner mit eigenem redis (Tag 7)
    gb_scanner2_name: "OpenVAS Scanner 2"                    # so heißt er in der Oberfläche (Aufgabe → Scanner)
    gb_compose: >-
      podman compose -p {{ gb_project }} -f {{ gb_dir }}/compose.yaml -f {{ gb_dir }}/compose.tls-pq.yaml
      {%- if gb_scanner2 | bool %} -f {{ gb_dir }}/compose.scanner2.yaml{% endif %}

  # systemctl --user und podman brauchen das Laufzeitverzeichnis des Benutzers.
  # default(''): Beim Faktensammeln selbst ist die UID noch unbekannt (z. B. bei --tags benutzer).
  environment:
    XDG_RUNTIME_DIR: "/run/user/{{ ansible_facts.user_uid | default('') }}"

  tasks:
    - name: Podman-API-Socket des Benutzers (für den Provider docker-compose)
      ansible.builtin.systemd:
        name: podman.socket
        scope: user
        enabled: true
        state: started

    - name: Arbeitsverzeichnis {{ gb_dir }}
      ansible.builtin.file:
        path: "{{ gb_dir }}"
        state: directory
        mode: "0755"

    - name: Offizielle compose.yaml holen (nur, wenn sie noch fehlt – Updates von Hand, siehe Tag 7)
      ansible.builtin.get_url:
        url: "{{ gb_compose_url }}"
        dest: "{{ gb_dir }}/compose.yaml"
        mode: "0644"

    - name: Ergänzung compose.tls-pq.yaml aus den Variablen erzeugen
      ansible.builtin.template:
        src: compose.tls-pq.yaml.j2
        dest: "{{ gb_dir }}/compose.tls-pq.yaml"
        mode: "0644"
      notify: Stack aktualisieren

    - name: Ergänzung compose.scanner2.yaml (zweiter Scanner) anlegen bzw. entfernen
      ansible.builtin.copy:
        src: "{{ playbook_dir }}/../greenbone/compose.scanner2.yaml"
        dest: "{{ gb_dir }}/compose.scanner2.yaml"
        mode: "0644"
      when: gb_scanner2 | bool
      notify: Stack aktualisieren

    - name: Ohne zweiten Scanner keine compose.scanner2.yaml (Container verschwinden beim nächsten up)
      ansible.builtin.file:
        path: "{{ gb_dir }}/compose.scanner2.yaml"
        state: absent
      when: not gb_scanner2 | bool
      notify: Stack aktualisieren

    - name: Alias gb in ~/.bashrc
      ansible.builtin.lineinfile:
        path: "{{ ansible_facts.user_dir }}/.bashrc"
        regexp: "^alias gb="
        line: "alias gb='{{ gb_compose }}'"

    - name: Verzeichnis für Benutzerdienste
      ansible.builtin.file:
        path: "{{ ansible_facts.user_dir }}/.config/systemd/user"
        state: directory
        mode: "0755"

    - name: Autostart-Dienst greenbone-compose.service
      ansible.builtin.template:
        src: greenbone-compose.service.j2
        dest: "{{ ansible_facts.user_dir }}/.config/systemd/user/greenbone-compose.service"
        mode: "0644"

    - name: Images ziehen – nur fehlende (beim ersten Mal ca. 9 GB, dauert)
      ansible.builtin.shell: |
        set -o pipefail
        {{ gb_compose }} config --images | sort -u | while read -r img; do
          podman image exists "$img" && continue
          podman pull -q "$img" >/dev/null || exit 1
          echo "gezogen: $img"
        done
      args:
        executable: /bin/bash
      register: gb_pull
      changed_when: "'gezogen:' in gb_pull.stdout"
      when: not ansible_check_mode     # async geht nicht im Probelauf (--check); ziehen würde ohnehin nichts „prüfen“
      async: 7200
      poll: 30

    - name: Stack starten und Autostart einschalten
      ansible.builtin.systemd:
        name: greenbone-compose.service
        scope: user
        daemon_reload: true
        enabled: "{{ gb_autostart }}"
        state: started

    - name: Zweiten Scanner bei gvmd anmelden (nur einmal; gvmd braucht nach dem ersten Start etwas Zeit)
      ansible.builtin.shell: |
        if grep -q /run/ospd/ospd-openvas-2.sock <<<"$({{ gb_compose }} exec -T -u gvmd gvmd gvmd --get-scanners 2>/dev/null)"; then
          echo "schon angemeldet"
        else
          {{ gb_compose }} exec -T -u gvmd gvmd gvmd --create-scanner="{{ gb_scanner2_name }}" \
            --scanner-type=OpenVAS --scanner-host=/run/ospd/ospd-openvas-2.sock --no-default-certs 2>/dev/null
        fi
      args:
        executable: /bin/bash
      register: gb_scanner2_reg
      changed_when: "'Scanner created' in gb_scanner2_reg.stdout"
      until: gb_scanner2_reg.rc == 0
      retries: 20
      delay: 15
      when: gb_scanner2 | bool and not ansible_check_mode

  handlers:
    - name: Stack aktualisieren      # erzeugt nur geänderte Container neu (z. B. nginx-tls-pq und nginx)
      # --remove-orphans: Container, die in keiner Compose-Datei mehr stehen (z. B. ospd-openvas-2 nach
      # gb_scanner2: false), werden entfernt statt als Waisen weiterzulaufen.
      ansible.builtin.command: "{{ gb_compose }} up -d --remove-orphans"
      changed_when: true
```

## material/ansible/templates/compose.tls-pq.yaml.j2

```yaml
# {{ ansible_managed }}
# compose.tls-pq.yaml – Greenbone-Oberfläche nur mit TLS 1.3 und Post-Quanten-Schlüsselaustausch (Tag 6)
#
# Erzeugt vom Playbook material/ansible/greenbone-podman.yml. Änderungen NICHT hier vornehmen,
# sondern an den Variablen gb_tls_protocols / gb_tls_groups im Playbook, dann das Playbook erneut laufen lassen.
#
# Ergänzt die offizielle compose.yaml, ohne sie zu verändern:
#   alias gb='{{ gb_compose }}'
#
# Wie es funktioniert: gvm-config erzeugt die nginx-Konfiguration im Volume nginx_config_vol.
# Der Dienst nginx-tls-pq legt danach eine zusätzliche Datei tls-pq.conf in dasselbe Volume.
# nginx liest alle *.conf aus diesem Verzeichnis; die Einstellungen gelten für den HTTPS-Server auf 443.
#
#   ssl_protocols {{ gb_tls_protocols }}      erlaubte TLS-Versionen
#   ssl_ecdh_curve {{ gb_tls_groups }}  erlaubte Verfahren für den Schlüsselaustausch
#
# Streng (Standard): nur TLSv1.3 und nur X25519MLKEM768 (X25519 + ML-KEM-768, FIPS 203).
# Ältere Clients, die X25519MLKEM768 nicht kennen, bekommen einen Handshake-Fehler. Übergangsweise
# (Clients prüfen!) lässt sich ein klassischer Rückfall erlauben:  -e gb_tls_groups=X25519MLKEM768:X25519
#
# Kontrolle (auf der VM, Kryptorichtlinie DEFAULT:PQ):
#   openssl s_client -connect 127.0.0.1:443 </dev/null 2>&1 | grep 'Negotiated TLS1.3 group'   → X25519MLKEM768
#   openssl s_client -connect 127.0.0.1:443 -tls1_2 </dev/null 2>&1 | grep -o 'alert protocol version'

services:
  nginx-tls-pq:
    image: registry.community.greenbone.net/community/nginx:latest
    entrypoint:
      - /bin/sh
      - -c
      - |
        cat > /mnt/nginx-conf/tls-pq.conf <<'EOT'
        # erzeugt von compose.tls-pq.yaml (nginx-tls-pq)
        ssl_protocols {{ gb_tls_protocols }};
        ssl_ecdh_curve {{ gb_tls_groups }};
        EOT
        chmod 644 /mnt/nginx-conf/tls-pq.conf
        cat /mnt/nginx-conf/tls-pq.conf
    volumes:
      - nginx_config_vol:/mnt/nginx-conf
    depends_on:
      gvm-config:
        condition: service_completed_successfully

  nginx:
    depends_on:
      nginx-tls-pq:
        condition: service_completed_successfully
```

## material/ansible/templates/greenbone-compose.service.j2

```text
# {{ ansible_managed }}
# Greenbone-Stack als systemd-BENUTZERdienst (rootless Podman + docker-compose-Provider), Tag 6
# Erzeugt vom Playbook material/ansible/greenbone-podman.yml nach ~/.config/systemd/user/.
# Voraussetzung: Linger für {{ gb_user }} (setzt das Playbook im Admin-Teil).
# Beim Booten führt der Dienst "podman compose up -d" aus und stellt damit den Soll-Zustand des Stacks her.
[Unit]
Description=Greenbone Community Edition (rootless podman compose)
After=podman.socket
Requires=podman.socket

[Service]
Type=oneshot
RemainAfterExit=yes
WorkingDirectory={{ gb_dir }}
ExecStart=/usr/bin/{{ gb_compose }} up -d
ExecStop=/usr/bin/{{ gb_compose }} stop
TimeoutStartSec=900

[Install]
WantedBy=default.target
```

## material/scripts/container-uebersicht.sh

```bash
#!/usr/bin/env bash
# container-uebersicht.sh – Überblick über alle Container auf diesem Host.
# Funktioniert mit Docker und Podman (rootless UND rootful).
# Aufruf: bash container-uebersicht.sh            (alles)
#         bash container-uebersicht.sh <filter>   (nur Container, deren Name <filter> enthält)

FILTER="${1:-}"

linie() { printf '%.0s=' $(seq 1 "${COLUMNS:-100}"); echo; }
titel() { echo; linie; echo "  $*"; linie; }

zeige() {   # $1 = Anzeigename, weitere = Befehl (docker | podman | sudo podman)
  local name="$1"; shift
  local cli=("$@")

  titel "$name"
  if ! "${cli[@]}" info >/dev/null 2>&1; then
    echo "  (nicht verfügbar oder keine Berechtigung)"
    return
  fi

  local f=()
  [[ -n "$FILTER" ]] && f=(--filter "name=$FILTER")

  echo "► Container (laufend / gesamt): $("${cli[@]}" ps -q "${f[@]}" | wc -l) / $("${cli[@]}" ps -aq "${f[@]}" | wc -l)"
  echo
  { printf 'NAME\tIMAGE\tSTATUS\tPORTS\n'
    "${cli[@]}" ps -a "${f[@]}" --format '{{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}' | sort; } \
    | column -t -s $'\t'

  echo
  echo "► Problemfälle (Exit-Code ≠ 0, unhealthy, restarting):"
  "${cli[@]}" ps -a "${f[@]}" --format '{{.Names}}\t{{.Status}}' \
    | grep -E 'Exited \([1-9][0-9]*\)|unhealthy|Restarting' | column -t -s $'\t' | sed 's/^/  /' \
    | grep . || echo "  keine"
  echo "  (Hinweis: Exit 137 = per SIGKILL beendet, z. B. OOM oder Stop-Timeout; 0 = sauber beendet)"

  echo
  echo "► Compose-Projekte (Anzahl Container):"
  "${cli[@]}" ps -a "${f[@]}" --format '{{.Labels}}' \
    | grep -o 'com.docker.compose.project=[^,]*' | cut -d= -f2 | sort | uniq -c | sed 's/^/  /' \
    || true

  if [[ "${cli[*]}" == *podman* ]]; then
    echo
    echo "► Pods:"
    "${cli[@]}" pod ps --format '{{.Name}}  {{.Status}}  Container: {{.NumberOfContainers}}' 2>/dev/null | sed 's/^/  /'
  fi

  echo
  echo "► Netzwerke:"
  "${cli[@]}" network ls --format '{{.Name}}  ({{.Driver}})' | sed 's/^/  /'

  echo
  echo "► Speicherbelegung:"
  "${cli[@]}" system df 2>/dev/null | sed 's/^/  /'
}

command -v docker >/dev/null && zeige "DOCKER" docker
if command -v podman >/dev/null; then
  zeige "PODMAN rootless (Benutzer $(id -un))" podman
  if sudo -n true 2>/dev/null; then
    zeige "PODMAN rootful (root)" sudo podman
  else
    titel "PODMAN rootful (root)"
    echo "  Für die root-Container: sudo -v ausführen und Skript erneut starten."
  fi
fi
command -v kubectl >/dev/null && kubectl get nodes >/dev/null 2>&1 && {
  titel "KUBERNETES (kubectl)"
  kubectl get pods -A -o wide
}
echo
```
