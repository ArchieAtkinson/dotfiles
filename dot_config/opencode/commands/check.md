---
description: Verify the current change with the narrowest useful command
agent: orchestrator
---

Choose the narrowest verification that proves the current change and run it
once. There is no mandatory suite: pick what the change actually needs, such as
`nix flake check`, `nh os switch --dry`, a targeted test, or `git diff --stat`
for a config-only edit.

Delegate the run to `worker-verify` when it is long or independent.

Report the exact command and its output. Fix failures the change caused; report
pre-existing failures instead of fixing them unasked. Do not re-run a check
whose inputs did not change.

$ARGUMENTS
