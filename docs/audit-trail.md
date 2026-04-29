# Audit Trail

Each job run appends one JSON object to `<job>/logs/chain.jsonl` with the following fields:

| Field         | Description                                                        |
|---------------|--------------------------------------------------------------------|
| `ts`          | ISO 8601 UTC timestamp of when the chain entry was appended.       |
| `job`         | Job name (matches the directory under `$DF_HOME`).                 |
| `prompt_hash` | SHA-256 of the `prompt.md` used for the run.                       |
| `output_hash` | SHA-256 of the JSON output file produced by claude.                |
| `prev_hash`   | The `this_hash` of the previous record, or 64 zeros for the first. |
| `this_hash`   | SHA-256 over the compact JSON of all other fields in this record.  |

## Verification

```
lib/verify-chain.sh <path-to-chain.jsonl>
```

The verifier walks each line, recomputes `this_hash` from the record (excluding `this_hash` itself), and confirms that each record's `prev_hash` matches the previous line's `this_hash`. It exits 0 with `OK: <N> records verified`, or 1 with `BROKEN at line <N>: ...` on the first failure.

## Properties

- **Append-only by design.** The harness only ever appends; it never rewrites prior lines.
- **Tamper-evident.** Mutating any field in any record breaks the chain at that line — both the recomputed `this_hash` and the next record's `prev_hash` will mismatch.
- **Self-contained**, but for evidentiary use, periodic notarization of the latest `this_hash` to a trusted external source (timestamping authority, public ledger, witness) is recommended.
