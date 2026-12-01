---
name: a-finding-count-of-zero-may-mean-no-path-recorded
description: a round-closing gate that counts findings from a ledger reads ZERO when no verdict PATH was recorded, so it passes having gated nothing — and the prior round's recorded remedy for it can be refused by construction
metadata:
  type: reference
scope: global
---

A gate that requires "every finding carries an outcome" reads the finding COUNT out of a ledger, and
the count is zero in two completely different worlds: the reviewers found nothing, and **the launcher
never recorded where the verdict was written**. Zero is the one value that makes the requirement
vacuous, so the round closes green having gated nothing.

Measured 2026-11-03 on `codex-converge`'s `loop.py`: the plan panel's launcher called
`loop.py run --kind review --name <lens>-rN` without `--out <verdict path>`, so every review `start`
event carried `out: null` and every `end` event carried no `verdict`. `round_findings` reads
`end.verdict or start.out`, found neither, and returned **zero findings for all four tracks** across
two rounds — while 44 real findings sat in the verdict files and were folded by hand.
`close-round` passed on every track. The fix is `--out` on the run itself, which mints exactly
`<name>#<index>` from the run's own row.

**The expensive half is that the PREVIOUS round had already noticed the symptom and recorded the
wrong cause.** Lever L7 said "launch every review through the scheduler" and prescribed a separate
`loop.py review record` per verdict. The reviews HAD gone through the scheduler, and the prescribed
remedy is **refused by construction**: `run --kind review --name X` already spends the name X for
that round, so a second row under that name is impossible (`CLASH_AFTER_SUCCESS`). The next round
dutifully implemented the remedy, logged `review_record_rc=5` four times into its own stamp, and
nobody compared that against the 0 it predicted. Both rounds' verdicts can now never be ledgered:
the ledger is append-only, the names are spent, and the rounds are closed.

So:

- **Reproduce a lever's or guard's own diagnosis before implementing its remedy.** A guard's message
  names the symptom it can see ("jobs launched outside the scheduler"), not the cause; here the cause
  was one unpassed flag, one level down.
- **Read a launcher's recorded return codes AGAINST the value they were supposed to be.** A stamp
  line is only evidence if something compares it; `rc=5` beside a comment promising `rc=0` sat
  unread through a whole round.
- **Make the gate assert its own input is nonzero.** The repair here puts
  `ledgered_findings <track>=<n>` in the launcher's stamp, so a silent regression reddens where a
  human looks, instead of closing a round on a count of nothing.
- **Do not move the unledgered artifacts out of the directory the guard scans.** That makes the guard
  read green by hiding its subject; report the incomplete record instead — see
  [[verify-claims-against-artifacts]] and [[absence-needs-a-probe-that-could-see-presence]].

Related: [[read-the-tool-error-before-routing-around]],
[[a-gate-may-not-read-its-verdict-from-the-gated-party]],
[[a-guard-must-be-satisfiable-not-just-failable]].
