#!/usr/bin/env bash
set -euo pipefail

DF_HOME="${DF_HOME:-$HOME/jobs}"
DF_SHARED="$DF_HOME/_shared"

log() {
  printf '[%s] %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$*"
}

die() {
  log "FATAL: $*"
  exit 1
}
