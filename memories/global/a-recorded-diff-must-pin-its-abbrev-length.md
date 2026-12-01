---
name: a-recorded-diff-must-pin-its-abbrev-length
description: git's default abbreviated-id length grows with the repo's object count, so any fixture recording diff BYTES reddens one day with no file changed — pass --abbrev=N on every recorded diff
metadata:
  type: feedback
---

Any test or fixture that records the BYTES of `git diff` / `git show` output (byte counts, token counts, content hashes) must pass a fixed `--abbrev=N` on every such call.
Git's default `core.abbrev=auto` lengthens shortened object ids as the object count grows, so each `index <a>..<b>` line gains one character per side and every recorded count moves by exactly 2 bytes per file, with no file changed and no commit to blame.

**Why:** measured 2026-11-23 in your-other-project: the nightly went red on six exact-byte review-eval tests when the repo crossed from 8 to 9 characters (~73.5k packed objects); a uniform +2 bytes per file was the signature.

**How to apply:** when exact diff byte counts drift by a constant per file, check `git rev-parse --short HEAD` length first. Pin with ONE exported constant (`RECORDED_DIFF_ABBREV = '--abbrev=8'`), set to the length the fixtures were recorded at, routed through one helper per file so no call can miss it; `--full-index` also works but re-records every fixture. A worktree-isolated session cannot test via `GIT_CONFIG_*` env injection, so test by editing the call sites. Related: [[pin-the-clock-in-clock-dependent-tests]].
