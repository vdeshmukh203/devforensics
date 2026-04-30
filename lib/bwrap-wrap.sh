#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

JOB="${1:?job required}"
PROMPT_FILE="${2:?prompt file required}"
ALLOWED_TOOLS="${3:?allowed tools required}"
MODEL="${4:-sonnet}"
PERM_MODE="${5:-plan}"

JOB_DIR="$DF_HOME/$JOB"
WORKDIR="$JOB_DIR/workdir"
INPUTS_DIR="$JOB_DIR/inputs"

[[ -d "$WORKDIR" ]] || die "workdir missing: $WORKDIR"

ARGS=(
  --ro-bind /usr /usr
  --ro-bind /etc /etc
  --proc /proc
  --dev /dev
  --tmpfs /tmp
  --tmpfs /run
  --tmpfs "$HOME"
  --bind "$HOME/.claude" "$HOME/.claude"
  --bind "$WORKDIR" "$WORKDIR"
  --setenv HOME "$HOME"
  --setenv PATH "/usr/bin:/usr/local/bin"
  --setenv USER "$USER"
  --unshare-pid --unshare-uts --unshare-ipc
  --die-with-parent --new-session
  --chdir "$WORKDIR"
)

for p in /bin /sbin /lib /lib64; do
  if [[ -L "$p" ]]; then
    ARGS+=(--symlink "$(readlink -f "$p")" "$p")
  elif [[ -e "$p" ]]; then
    ARGS+=(--ro-bind "$p" "$p")
  fi
done

if [[ -d "$INPUTS_DIR" ]] && [[ -n "$(ls -A "$INPUTS_DIR" 2>/dev/null)" ]]; then
  ARGS+=(--ro-bind "$INPUTS_DIR" "$INPUTS_DIR")
fi

exec bwrap "${ARGS[@]}" -- claude -p "$(cat "$PROMPT_FILE")" \
  --model "$MODEL" \
  --allowedTools "$ALLOWED_TOOLS" \
  --permission-mode "$PERM_MODE" \
  --output-format json
