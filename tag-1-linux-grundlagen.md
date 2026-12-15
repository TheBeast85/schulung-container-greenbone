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

**Aufgabe 4.1:** Gib alle Zeilen aus `/etc/services` aus, die den Port `9392` oder `443/tcp` enthalten. (Lösung in `loesungen.md`.)

## Hands-on 5 – Benutzer, Gruppen, Rechte, sudo

> **Wozu?** Rechte entscheiden, wer was darf – auf dem Host und im Container. Tag 6 baut darauf auf (rootless Podman, Volume-Rechte, UID 1001 im Container).
> **Was passiert?** Wir lesen `ls -l` Spalte für Spalte, legen einen Testbenutzer an, ändern Rechte mit `chmod`/`chown` und sehen, wie `sudo` über die Gruppe `wheel` freigeschaltet wird.
> **Erfolg erkennst du an:** Du kannst begründen, warum ein Benutzer eine Datei lesen darf oder nicht, und `id` zeigt die erwarteten Gruppen.

### Theorie

```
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

- Eselsbrücken zu Tag 1 wiederholen (Kapitel [Eselsbrücken](eselsbruecken.md))
- Tageslog `~/tageslog.md` mit allen neuen Befehlen ergänzen
- VM herunterfahren (`sudo poweroff`), **Snapshot `t1-basis`**
