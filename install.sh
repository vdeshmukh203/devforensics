#!/usr/bin/env bash
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DF_HOME="${DF_HOME:-$HOME/jobs}"
SYSTEMD="$HOME/.config/systemd/user"

mkdir -p "$DF_HOME/_shared" "$SYSTEMD"
chmod 700 "$DF_HOME/_shared"

cp "$REPO"/systemd/*.service "$SYSTEMD/"
cp "$REPO"/systemd/*.path    "$SYSTEMD/"

systemctl --user daemon-reload

if [[ ! -d "$DF_HOME/llmcapture-audit" ]]; then
  cp -r "$REPO/jobs.example/llmcapture-audit" "$DF_HOME/"
fi

cat <<EOF

devforensics installed.

Next steps:

  1. One-time OAuth (interactive):
       claude

  2. Verify auth:
       $REPO/lib/healthcheck.sh

  3. Stage llmcapture into the workdir:
       cp -r ~/code/llmcapture/* $DF_HOME/llmcapture-audit/workdir/

  4. Run the example job:
       systemctl --user start claude-job@llmcapture-audit

  5. Inspect logs:
       journalctl --user -u claude-job@llmcapture-audit -n 100 --no-pager

EOF
