#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

mkdir -p "$DF_SHARED"
HEALTH="$DF_SHARED/.last-health"

OUTPUT=""
if OUTPUT=$(timeout "${HEALTHCHECK_TIMEOUT:-30}" claude -p "Reply with exactly: ok" \
    --output-format json --permission-mode plan 2>&1); then
  if printf '%s' "$OUTPUT" | jq -e '.result' >/dev/null 2>&1; then
    date -u +%Y-%m-%dT%H:%M:%SZ > "$HEALTH"
    log "healthcheck OK"
    exit 0
  fi
fi

FAIL_FILE="${HEALTH}.fail-$(date -u +%s)"
printf '%s\n' "$OUTPUT" > "$FAIL_FILE"
"$SCRIPT_DIR/notify.sh" \
  "devforensics: auth FAILED on $(hostname)" \
  "Re-auth required. Run: claude (interactively)"
log "healthcheck FAILED — see $FAIL_FILE"
exit 1
