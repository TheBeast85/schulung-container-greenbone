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

```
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

```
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
