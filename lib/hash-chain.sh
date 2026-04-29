#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

JOB="${1:?job required}"
PROMPT_FILE="${2:?prompt file required}"
OUTPUT_FILE="${3:?output file required}"

CHAIN_DIR="$DF_HOME/$JOB/logs"
CHAIN="$CHAIN_DIR/chain.jsonl"
mkdir -p "$CHAIN_DIR"

PH=$(sha256sum "$PROMPT_FILE" | awk '{print $1}')
OH=$(sha256sum "$OUTPUT_FILE" | awk '{print $1}')

if [[ -s "$CHAIN" ]]; then
  PV=$(tail -n 1 "$CHAIN" | jq -r '.this_hash')
else
  PV="0000000000000000000000000000000000000000000000000000000000000000"
fi

TS=$(date -u +%Y-%m-%dT%H:%M:%SZ)

PAYLOAD=$(jq -nc \
  --arg ts "$TS" \
  --arg job "$JOB" \
  --arg ph "$PH" \
  --arg oh "$OH" \
  --arg pv "$PV" \
  '{ts:$ts, job:$job, prompt_hash:$ph, output_hash:$oh, prev_hash:$pv}')

TH=$(printf '%s\n' "$PAYLOAD" | sha256sum | awk '{print $1}')

printf '%s' "$PAYLOAD" \
  | jq -c --arg th "$TH" '. + {this_hash:$th}' \
  >> "$CHAIN"

log "chain appended: job=$JOB this_hash=$TH"
