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
