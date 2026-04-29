#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

echo "==> Tree"
ls lib systemd jobs.example/llmcapture-audit

echo "==> shellcheck"
shellcheck lib/*.sh install.sh test/integration/smoke.sh || true

echo "==> Hash chain self-test"
TMP=$(mktemp -d)
export DF_HOME="$TMP"
mkdir -p "$TMP/selftest/logs"

echo "prompt-a" > "$TMP/p1.md"
echo "out-a"    > "$TMP/o1.json"
echo "prompt-b" > "$TMP/p2.md"
echo "out-b"    > "$TMP/o2.json"

"$ROOT/lib/hash-chain.sh" selftest "$TMP/p1.md" "$TMP/o1.json"
"$ROOT/lib/hash-chain.sh" selftest "$TMP/p2.md" "$TMP/o2.json"

"$ROOT/lib/verify-chain.sh" "$TMP/selftest/logs/chain.jsonl"

echo "==> Tamper detection test"
sed -i 's/prompt_hash/PROMPT_HASH/' "$TMP/selftest/logs/chain.jsonl"

if "$ROOT/lib/verify-chain.sh" "$TMP/selftest/logs/chain.jsonl"; then
  echo "FAIL: tamper undetected"
  exit 1
else
  echo "PASS: tamper detected"
fi

echo "==> All smoke tests passed"
