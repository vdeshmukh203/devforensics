#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

JOB="${1:?job name required}"
JOB_DIR="$DF_HOME/$JOB"
[[ -d "$JOB_DIR" ]] || die "job directory missing: $JOB_DIR"

if [[ -f "$DF_SHARED/.env" ]]; then
  # shellcheck disable=SC1091
  source "$DF_SHARED/.env"
fi

CONFIG="$JOB_DIR/config.env"
[[ -f "$CONFIG" ]] || die "config.env missing: $CONFIG"
# shellcheck disable=SC1090
source "$CONFIG"

if ! "$SCRIPT_DIR/healthcheck.sh"; then
  "$SCRIPT_DIR/notify.sh" "[$JOB] aborted: auth failure" "healthcheck failed; re-auth claude"
  exit 1
fi

TS=$(date -u +%Y%m%dT%H%M%SZ)
LOGS_DIR="$JOB_DIR/logs"
mkdir -p "$LOGS_DIR"
OUT="$LOGS_DIR/${JOB}-${TS}.json"

PROMPT_FILE="$JOB_DIR/prompt.md"
[[ -f "$PROMPT_FILE" ]] || die "prompt.md missing: $PROMPT_FILE"

set +e
"$SCRIPT_DIR/bwrap-wrap.sh" \
  "$JOB" \
  "$PROMPT_FILE" \
  "$ALLOWED_TOOLS" \
  "${MODEL:-sonnet}" \
  "${PERM_MODE:-plan}" \
  > "$OUT"
RC=$?
set -e

if [[ $RC -eq 0 ]]; then
  "$SCRIPT_DIR/hash-chain.sh" "$JOB" "$PROMPT_FILE" "$OUT"
  SUMMARY=$(jq -r '.result // "ok"' "$OUT" 2>/dev/null | head -c 200)
  [[ -n "$SUMMARY" ]] || SUMMARY="ok"
  "$SCRIPT_DIR/notify.sh" "[$JOB] ok" "$SUMMARY"
  log "job $JOB completed; output=$OUT"
else
  "$SCRIPT_DIR/notify.sh" "[$JOB] FAILED rc=$RC" "see $OUT"
  log "job $JOB FAILED rc=$RC; output=$OUT"
  exit "$RC"
fi
