#!/usr/bin/env bash
# Start the InstaBox machine again if it is paused or stopped (and not in a cooldown).
set -uo pipefail
API="https://api.instabox.sh/v1/machines/${MACHINE_ID}"
H=(-H "X-API-Key: ${INSTABOX_API_KEY}")

m=$(curl -sS -m 30 "${H[@]}" "$API") || { echo "::warning::API unreachable"; exit 0; }
state=$(jq -r '.state // empty' <<<"$m")
cooldown=$(jq -r '.cooldownUntil // empty' <<<"$m")
maxrun=$(jq -r '.maxRunMinutes // empty' <<<"$m")
started=$(jq -r '.runStartedAt // empty' <<<"$m")
echo "state=$state maxRun=$maxrun runStartedAt=$started cooldownUntil=$cooldown"

case "$state" in
  running) exit 0 ;;
  creating|starting|resuming|stopping|suspending) echo "in progress, wait"; exit 0 ;;
  deleting|deleted|"") echo "::warning::state=$state, nothing to do"; exit 0 ;;
esac

if [[ -n "$cooldown" ]] && (( $(date -d "$cooldown" +%s) > $(date +%s) )); then
  echo "cooldown until $cooldown, wait"; exit 0
fi

r=$(curl -sS -m 60 -X POST "${H[@]}" -H "Idempotency-Key: gha-$(date +%s)-$RANDOM" \
     -H "Content-Type: application/json" -d '{}' "$API/start")
echo "::notice::state=$state -> start: $(jq -c '{id, state, error}' <<<"$r" 2>/dev/null || echo "$r")"
