# Schulung: Container mit Docker, Kubernetes und Podman – bis zum eigenen Greenbone-Schwachstellenscanner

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
| 0 | [00-laborumgebung.md](00-laborumgebung.md) | Vorbereitung durch den Trainer: VMs, Netzwerk, Subscriptions |
| 1 | [tag-1-linux-grundlagen.md](tag-1-linux-grundlagen.md) | RHEL 9 installieren, SSH, Shell, Dateien, Rechte, Pakete, Dienste, Netzwerk, Firewall, SELinux |
| 2 | [tag-2-docker-grundlagen.md](tag-2-docker-grundlagen.md) | Container-Konzept, Docker installieren, Images, Container, **bash im Container**, Volumes, Dockerfile, Compose, **Skalieren**, **Überblick behalten** |
| 3 | [tag-3-kubernetes.md](tag-3-kubernetes.md) | Kubernetes-Konzepte, k3s, Pods/Deployments/Services, `kubectl exec`, Skalieren, Self-Healing, Namespaces |
| 4 | [tag-4-greenbone-docker-netzwerk.md](tag-4-greenbone-docker-netzwerk.md) | **Docker-Netzwerk, NAT, Port-Publishing, Firewall**, isoliert testen, Route statt NAT, Ziel-Container bauen, Greenbone-Stack unter Docker |
| 5 | [tag-5-podman.md](tag-5-podman.md) | Podman installieren, rootless vs. rootful, Pods, `podman kube`, Quadlet, Cockpit |
| 6 | [tag-6-greenbone-podman.md](tag-6-greenbone-podman.md) | **Ansible** (Playbook von VM1 aus), Greenbone CE auf Podman **rootless** (ohne sudo), Feed, Zugriff per SSH-Tunnel, Autostart als Benutzerdienst |
| 7 | [tag-7-scan-und-abschluss.md](tag-7-scan-und-abschluss.md) | Ziel/Aufgabe anlegen, Scan, Bericht, Befund nachweisen, Patch, Re-Scan, Betrieb, **Greenbone skalieren (zweiter OpenVAS-Scanner, zweite Instanz)**, Prüfung |

Begleitmaterial:

- [cheatsheet.md](cheatsheet.md) – Docker ↔ Podman ↔ kubectl, Linux-Grundbefehle, Skalieren, „Überblick behalten“, Tastenkürzel
- `handout/spickzettel.pdf` – **zum Ausdrucken für die TN**: zwei A4-Seiten mit Tastenkürzeln (deutsche Tastatur: Sonderzeichen, Kopieren/Einfügen je Terminal, bash, Tabs, tmux, Container-Shells) und den wichtigsten Befehlen (Quelle: `handout/spickzettel.html`)
- [eselsbruecken.md](eselsbruecken.md) – Merksprüche zu den wichtigsten Befehlen, nach Tagen geordnet
- [loesungen.md](loesungen.md) – Lösungen zu Kontrollfragen und Übungen (nur für den Trainer)
- [material/](material/) – Dockerfiles, Compose-Dateien, Kubernetes-Manifeste, Hilfsskripte

## 4. Laborarchitektur

```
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
- Variante mit nur einer VM: siehe [00-laborumgebung.md](00-laborumgebung.md), Abschnitt „Ein-VM-Variante“.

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

- 2 VMs gemäß [00-laborumgebung.md](00-laborumgebung.md) (oder physische Rechner)
- Internetzugang aus den VMs (Paketquellen, Container-Registries, Greenbone-Feed)
- kostenlose **Red Hat Developer Subscription** (bis zu 16 Systeme) oder alternativ Rocky Linux 9 / AlmaLinux 9 (befehlskompatibel)
- Arbeitsplatz des TN mit SSH-Client (Windows Terminal / PowerShell `ssh`, PuTTY oder MobaXterm) und Browser

## Repository und Confluence-Import

> Dieser Abschnitt steht nur auf GitHub und wird nicht nach Confluence übernommen.

| Pfad | Inhalt |
|---|---|
| `*.md` im Hauptordner | Unterlagen, je Tag eine Datei (Quelle, hier wird bearbeitet) |
| `material/` | Dateien für die Übungen (auf die VMs kopieren) |
| `confluence/Schulung-Container-Greenbone.md` | **eine** Datei mit allen Kapiteln und dem Material im Anhang, für den Wiki-Import (wird erzeugt) |
| `tools/build_confluence_md.py` | erzeugt die Confluence-Datei |

**Confluence-Datei neu erzeugen** (nach jeder Änderung an den Unterlagen):

```bash
python3 tools/build_confluence_md.py
```

Die GitHub-Action prüft bei jedem Push, ob die Datei aktuell ist.

**Import in Confluence**

- *Confluence Cloud:* neue Seite anlegen, Titel setzen, den Inhalt von `confluence/Schulung-Container-Greenbone.md` (Raw-Ansicht auf GitHub → alles kopieren) in den Editor **einfügen**. Der Editor wandelt Markdown beim Einfügen um: Überschriften, Tabellen, Code-Blöcke mit Syntaxhervorhebung, Zitate und Listen. Danach oben `/Inhaltsverzeichnis` (Table of Contents) einfügen.
- *Confluence Data Center/Server:* *Einfügen → Markup → Markdown* wählen und den Inhalt einfügen, oder das Markdown-Makro verwenden.
- Bei sehr langen Seiten kann man die Datei an den `# `-Kapitelüberschriften auf Unterseiten aufteilen (eine Seite je Tag).

Die Datei enthält bewusst kein HTML, sondern nur Standard-Markdown (GFM). Links zwischen den Kapiteln werden zu Kapitelnamen, Verweise auf `material/` zu Links in dieses Repository, und Checkbox-Listen zu ☐-Zeichen, damit Confluence keine Aufgaben daraus macht.
