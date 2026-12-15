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

```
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

Drei Pods sind kaputt. Für jeden: Ursache finden (`describe`, `logs`, `logs --previous`, `get events`), Datei korrigieren, erneut `apply`. Erwartete Ursachen: falscher Image-Name, Container beendet sich sofort (CrashLoopBackOff), zu wenig Speicher (OOMKilled). Lösungen in `loesungen.md`.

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

- Eselsbrücken zu Tag 3 wiederholen (Kapitel [Eselsbrücken](eselsbruecken.md))

Tageslog ergänzen, Snapshot `t3-k8s`.
