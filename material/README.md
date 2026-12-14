# Begleitmaterial

Auf die VMs kopieren (vom Arbeitsplatz aus, im Ordner der Schulung):

```bash
scp -r material schulung@192.168.56.10:~/     # VM1, Tag 2
scp -r material schulung@192.168.56.20:~/     # VM2, Tag 5
```

| Pfad | Tag | Inhalt |
|---|---|---|
| `compose-demo/` | 2, 5 | nginx + redis + Werkzeug-Container, Compose-Grundlagen |
| `k8s/01…06-*.yaml` | 3, 5 | Pod, Zwei-Container-Pod, Deployment, Services, ConfigMap/Secret, Fehlersuche-Parcours |
| `ziel/` | 4, 7 | **absichtlich veraltetes Scan-Ziel** (Apache 2.4.49, Redis 5 ohne Passwort) + `compose.patch.yaml` für den Re-Scan |
| `podman/kursweb.container` | 5 | Quadlet-Beispiel (systemd-Autostart) |
| `greenbone/gb-status.sh` | 6, 7 | Kurzstatus des Greenbone-Stacks (Docker oder Podman) |
| `greenbone/feed-update.sh` | 7 | Feed-Update mit Schutzprüfungen (lädt Scanner gerade? übernimmt gvmd noch?) |
| `greenbone/greenbone-feed-update.service/.timer` | 7 | Bonus: wöchentliches automatisches Feed-Update |
| `greenbone/greenbone-compose.service` | 6 | Bonus: Stack als systemd-Dienst |
| `scripts/container-uebersicht.sh` | ab 2 | Überblick über alle Container (Docker, Podman root + Benutzer, Kubernetes) |

⚠️ `ziel/` nur im isolierten Labornetz betreiben und nach der Schulung entfernen.

**Getestet (Dez. 2026):**
- Ziel-Container und Patch-Override mit Docker 29 / Compose 5
- Greenbone-Compose (gvmd 26.46.0) auf Rocky Linux 9.9 mit Podman 5.8.2, rootful, Provider `docker-compose-plugin` 5.8.1 über `podman.socket`: Stack startet vollständig, VTs geladen, GMP erreichbar
- podman-compose 1.5.0: Fehler beim Start von gvmd (Volume-Rechte), siehe Tag 6, Hands-on 3
