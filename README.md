# devforensics

Auditable, sandboxed harness for unattended Claude Code execution. Forensic-grade SHA-256 hash chain audit log, bubblewrap filesystem isolation, systemd-driven scheduling. Designed for academic and legal-evidentiary use.

## Status

v0.1 — L1 sandboxing only (filesystem isolation via bubblewrap). Network is shared with the host. L2 sandboxing (network namespace + egress filter restricting traffic to Anthropic API endpoints) is planned for v0.2.

## Install

```
./install.sh
```

## Documentation

- [docs/architecture.md](docs/architecture.md) — runtime flow
- [docs/threat-model.md](docs/threat-model.md) — what v0.1 defends against and what it doesn't
- [docs/audit-trail.md](docs/audit-trail.md) — hash chain format and verification

## Citation

See [CITATION.cff](CITATION.cff).

## License

Apache-2.0. See [LICENSE](LICENSE).
