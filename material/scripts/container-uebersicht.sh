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
