# Threat Model

## In scope

- Agent escapes its workdir.
- Agent reads or writes secrets outside allowed paths.
- Agent invokes shell commands not in the per-job allowlist.
- Tampering with the audit log post-hoc.

## Out of scope (v0.1)

- Network exfiltration to non-Anthropic hosts (deferred to v0.2/L2 with network namespace + egress filter).
- Host kernel exploits.
- Compromised Anthropic API endpoint.
- Physical access to the host.

## Mitigations

- Bubblewrap filesystem isolation: `/usr` and `/etc` read-only; `$HOME` is a tmpfs except for the bind-mounted `~/.claude` (auth) and the per-job `workdir`.
- Per-job tool allowlist via `--allowedTools`, with explicit Bash command patterns.
- SHA-256 hash chain over (prompt, output) on every run, in append-only `chain.jsonl`.
- Read-only bind mount of the per-job `inputs/` directory; `workdir/` is the only writable path.
