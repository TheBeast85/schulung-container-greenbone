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
