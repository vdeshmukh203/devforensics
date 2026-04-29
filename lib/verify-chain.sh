#!/usr/bin/env bash
set -euo pipefail

CHAIN="${1:?chain file required}"

if [[ ! -s "$CHAIN" ]]; then
  echo "BROKEN: chain file empty or missing: $CHAIN"
  exit 1
fi

PREV="0000000000000000000000000000000000000000000000000000000000000000"
LINE=0

while IFS= read -r REC; do
  LINE=$((LINE + 1))
  CLAIMED_PREV=$(printf '%s' "$REC" | jq -r '.prev_hash')
  CLAIMED_THIS=$(printf '%s' "$REC" | jq -r '.this_hash')

  if [[ "$CLAIMED_PREV" != "$PREV" ]]; then
    echo "BROKEN at line $LINE: prev_hash mismatch"
    exit 1
  fi

  RECOMPUTED=$(printf '%s' "$REC" | jq -c 'del(.this_hash)' | sha256sum | awk '{print $1}')

  if [[ "$RECOMPUTED" != "$CLAIMED_THIS" ]]; then
    echo "BROKEN at line $LINE: this_hash mismatch"
    exit 1
  fi

  PREV="$CLAIMED_THIS"
done < "$CHAIN"

echo "OK: $LINE records verified"
exit 0
