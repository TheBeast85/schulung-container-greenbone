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

ospd=$($ENGINE ps --filter "label=com.docker.compose.project=$P" --format '{{.Names}}' | grep ospd-openvas)
gvmd=$($ENGINE ps --filter "label=com.docker.compose.project=$P" --format '{{.Names}}' | grep -- '[-_]gvmd[-_]')

echo; echo "== Scanner (ospd-openvas): letzter VT-Ladevorgang"
[ -n "$ospd" ] && $ENGINE logs "$ospd" 2>&1 | grep -E 'Loading VTs|Finished loading VTs' | tail -1

echo; echo "== gvmd: letzte Feed-Meldungen"
[ -n "$gvmd" ] && $ENGINE logs "$gvmd" 2>&1 | grep -iE 'sync_|update|SCAP|CERT|nvt' | tail -4

echo; echo "== RAM-Verbrauch (Top 5)"
$ENGINE stats --no-stream --format '{{.Name}}\t{{.MemUsage}}' 2>/dev/null | grep "$P" \
  | sed "s/^${P}[-_]//" | sort -t$'\t' -k2 -h -r | head -5 | column -t -s $'\t'

echo; echo "Feed vollständig? → Weboberfläche: Administration → Feed Status (alles 'Current')"
