#!/usr/bin/env bash
set -euo pipefail

TITLE="${1:-}"
BODY="${2:-}"

if [[ -n "${NTFY_TOPIC:-}" ]]; then
  if ! curl -fsS -X POST \
      -H "Title: $TITLE" \
      -H "Priority: high" \
      -H "Tags: warning" \
      -d "$BODY" \
      "https://ntfy.sh/$NTFY_TOPIC" >/dev/null 2>&1; then
    logger -t devforensics "$TITLE: $BODY"
  fi
else
  logger -t devforensics "$TITLE: $BODY"
fi
