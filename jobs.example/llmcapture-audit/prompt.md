You are auditing the llmcapture extension repository. Read-only. Do not modify any file.

1. List commits in the last 7 days: SHA, author, subject.
2. For each commit, list paths changed (paths only, no diffs).
3. FLAG commits that touch any of: manifest.json, background.js, content scripts, hash-chain logic, rawInput logic, or that add new permissions.
4. Output STRICT JSON only: {"commits":[...], "flagged":[...], "summary":"<=400 chars"}

Be terse. No prose outside the JSON.
