---
name: a-pipefailed-grep-q-makes-the-passing-branch-unreachable
description: "Under `set -o pipefail`, `producer | grep -q X` exits 141 when X IS found (grep quits, the producer takes SIGPIPE), so only the PASSING side breaks — count with `grep -c` instead"
metadata:
  node_type: memory
  type: reference
  scope: global
---

`grep -q` exits on its **first** match. Its upstream producer then writes into a closed pipe, takes `SIGPIPE`, and exits 141 — and `pipefail` makes the **pipeline's** status that 141. So the branch is false exactly when the pattern IS present, and true-ish behaviour survives only in the negative case, where grep reads to EOF and exits 1 honestly.

Measured 2026-11-17 on `git show HEAD:src/core/migrate.ts | grep -q cohort_drop_day`:

| form | exit |
| --- | --- |
| with `pipefail`, token present | **141** |
| without `pipefail`, token present | 0 |
| with `pipefail`, token absent | 1 |

**The rate depends on how much the producer still has to write, so this often presents as a FLAKE rather than a certainty.** The producer only sees `EPIPE` if it is still writing after grep quits; whatever it has already pushed into the 64 KB pipe buffer costs it nothing. A producer with a lot left after the match fails every time, which is the deterministic table above. A producer with little left usually finishes, and the defect becomes a low-rate intermittent. Measured 2026-11-21 on `caddy list-modules | grep -q '^http.handlers.rate_limit$'`, where the match is at line 139 of about 170 lines: **4 failures in 250 runs, about 1.6%**, every failure `rc=141`. My first single-shot reproduction PASSED, and I wrote the mechanism off as refuted on that one sample — a rate is never one sample a side (`[[an-intermittent-failure-is-a-rate-not-an-environment]]`). This is the worse presentation of the two: the message accuses a healthy dependency ("this caddy has no rate_limit module", about a binary that carried the module), and a re-run usually clears it, so nobody files it.

**`grep -c` has the same fail-direction, for a different reason, and it bites in an `&&` chain.** `grep -c` exits **1 when the count is zero**, which is very often the answer you wanted — "nothing forbidden is tracked", "no match survived". So `git add … && n=$(git ls-files | grep -c node_modules) && git commit …` **never reaches the commit** on a clean tree: the chain breaks on success, the commit is silently skipped, and the reported exit of 1 with `HEAD` unchanged reads exactly like a refused commit rather than a command that never ran (measured 2026-11-29; the staged index survived, so the repair was simply to run the commit on its own line). Put a counting probe on its OWN line, read it into a variable, and compare the variable — never let `grep -c` stand as a link in a chain whose later links are the work.

**This is the fail-direction that hides.** Only the passing side was broken, so the check refused exactly the state it existed to confirm — a lane's `done-check` reported `deployed image gh-fbfea4c1… predates the change` about an image whose own `GH_SHA` label was that very merge commit. Nothing had ever revealed it, because a done-check is only ever run **before** its merge, where failing is expected and its author read the exit as one of the failures they were already expecting (`[[a-guard-must-be-satisfiable-not-just-failable]]`, `[[a-declared-gate-command-may-never-have-been-run]]`).

**How to apply.** The cheapest repair is to drop `-q` and redirect: `producer | grep -- PATTERN >/dev/null`. Without `-q` grep must read to end of input in order to print every match, so the producer always completes its writes, and the pattern, flags, operands and exit codes are all unchanged — which makes it one token per site and reviewable at a glance across a whole sweep (measured 2026-11-21: 17 sites in 7 scripts, `shellcheck` clean, the gate's own four test scripts still green). Use the counting form instead when you want the count itself: `n=$(producer | grep -c -- PATTERN)` then `[ "${n:-0}" -gt 0 ]`, with `${n:-0}` because a failed producer yields an empty string that `[ -gt ]` cannot parse. `grep -qc` does **not** help — measured 141 too, since `-q` still short-circuits. Then pin the repair **in both directions** on real subjects (here: the merge commit passes with 28 mentions, the pre-change commit is refused with 0); a one-sided test of a predicate like this is what let the original through. Sweep the shape across sibling scripts (`grep -rn '| *grep -q' --include='*.sh'`) and state the count you found; then hold it with a guard whose population comes from `git ls-files` (`[[a-text-guards-population-must-come-from-version-control]]`), and run that guard against the UNFIXED tree so its hit count EQUALS what the sweep rewrote — that equality is the only check that the rule and the sweep are one rule. Two sites in one sweep were worth more than the one that fired: a `will_run()` helper that fails OPEN, silently skipping a check while the run still reports success, and a provisioning script where `caddy list-modules | grep -q … || die` would kill a deploy AFTER a successful install and name the wrong cause.
