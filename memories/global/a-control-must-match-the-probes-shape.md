---
name: a-control-must-match-the-probes-shape
description: A control that exercises a probe's components in isolation does not control the probe; reproduce the failing measurement's SHAPE, and never read an exit status off a compound command line
metadata:
  type: feedback
  scope: global
---

A compound command line exits with the status of its **last** component, and the background-task
harness reports that line's status. Two shapes, one defect:

```sh
long_command > out.log 2>&1; echo "EXIT=$?"; tail -25 out.log   # reports tail's exit
v=$(long_command | tail -1); ec=$?                              # reports tail's exit
```

Both report **`tail`'s** status — always 0 — no matter what `long_command` did. The `;` form is the
one people quote; the **pipe** form is the one that actually ships, because piping a verbose command
into `tail` to keep a log readable is the same reflex that makes the bug invisible. Capture the
status into a variable the instant the command returns, with nothing between
(`out=$(long_command 2>&1); ec=$?`), and trim for display **afterwards** — never inside the
substitution whose status you are about to read. Or run the command bare and let the harness report
it. In zsh a pipeline's real statuses are in `$pipestatus` (`${PIPESTATUS[@]}` is the bash spelling),
but reaching for that is a sign the pipe belongs on a later line.

The instrument this defends is a **polling predicate**, which is where it costs the most: a poll
loop that misreads its predicate's status does not merely mis-report once, it exits early and
certifies the thing it was watching. Measured 2026-09-08: a CI poll written `v=$(ci-green.sh | tail
-1); ec=$?` exited on poll 1 with `CI_GREEN_EXIT=0` while the verdict text it had just captured, and
written to its own log, read `NOT-GREEN ... still running` with ten jobs unfinished. The control is
cheap and must reproduce the SHAPE: run the same predicate against the same live state through the
corrected capture and require the opposite answer — 1 where the broken form read 0.

**Why:** measured 2026-09-01. A full vitest suite printed `Tests 5 failed` and the harness reported
exit 0, which reads as a catastrophic CI-integrity defect: `npm test` gates a required check, so a
red suite could certify green. I opened a lane on it. Vitest had exited **1** the whole time, and my
own output carried `EXIT=1` on line 1 — directly above the summary table I was quoting from. I
quoted the table and never read the line above it.

**The part worth keeping is why the controls missed it.** I ran two, both sound, both aimed at the
wrong thing:

- a deliberately failing single test file exited 1 → proved vitest's exit code works, which nothing
  disputed;
- a backgrounded `exit 3` was reported as exit 3 → proved the harness propagates a non-zero status
  **of a bare command**, which is precisely not the shape that failed.

Each control tested a *component* of the probe. Neither reproduced the probe's **shape** — a
compound line ending in a formatting command — which is where the status was lost. A control that
cannot fail the way the real measurement failed is not a control for it; it is a second, unrelated
measurement that happens to be green.

**A second shape, measured the same day, worth naming separately: a tool that resolves what it
inspects from a FIXED path cannot be controlled by copying the tool.** `fleet doctor` reports whether
each of its dependencies is installed, reading them from `BIN="$HOME/.claude/bin"` — a hardcoded
absolute path, not its own location. My control copied `bin/` into a sandbox, deleted one dependency
from the copy, and ran the copy: doctor read the *real* install, found the file present, and printed
`ok`. The control looked exactly right — break it, run it, expect MISSING — and could not possibly
have failed, because the thing it broke was not the thing under inspection. The fix was to build a
whole fake install under a sandbox `$HOME` and run with `HOME=` pointed at it. **Ask what the tool
DEREFERENCES, not what you executed** — and note this control was only diagnosable because it FAILED
loudly; the same mistake in a passing direction is a green test of nothing.

**A third shape, measured 2026-09-23: SIZE is part of the shape, and a quota refuses by size.** A
Codex review panel was blocked by `You hit your spend cap set by the owner of your workspace`. The
availability re-probe was a two-word prompt, and on the cheapest tier it answered cleanly — so I
recorded that the cap had cleared and launched the two blocked lenses. They died in under a minute
on that same error. Probing properly: the two-word prompt passes on `luna` and fails on `sol` and
`solx`, while the REAL 10 KB lens prompt is refused on **every** tier, `luna` included. The cap does
not gate on tier, it gates on the size of the request, so a trivially small call slips through and a
green reading from it means nothing at all.

The first read of that — "the cap is tier-scoped" — was also wrong, and for the same reason: I had
varied the tier while holding the size fixed at the one value that was not representative. **Vary
the axis you are making a claim about, and hold the probe at the WORKLOAD's shape while you do it.**
For an availability or quota check that means sending something the size of the real job; anything
smaller is a second measurement that happens to be green. The cost of getting this wrong is not just
a wrong note — I wrote a false "unblocked" into a handoff file and had to take it back one launch
later, and a successor acting on it would have reported a panel as buyable that was not.

So: before trusting a control, state the exact shape of the thing that failed and check the control
has that shape. And when a striking result rests on one probe you wrote yourself, re-read the probe's
own full output before writing it up — the refutation is often already in it.

**A MODE is part of the shape.** Measured 2026-11-18: a control for "does `--mute-audio` reach the
browser?" was run HEADLESS while the subject is HEADFUL, and it read the flag as present on BOTH
sides, because Playwright injects `--mute-audio` itself in headless. The control therefore could not
see the flag's absence and proved nothing. Re-run headful — the subject's own mode — and the two
sides separated cleanly: zero mute tokens without the argument, exactly one with it. Any switch that
changes what the environment supplies (headless, a CI flag, a test-only default, a debug build) must
be set the way the subject sets it, or the control is a different experiment.

**A fourth shape, measured 2026-12-01: a positive control must CALL the assertion under test, not
re-implement it.** Two test files each held a parity case comparing a hand-transcribed TypeScript copy
against the Python value, and beneath each sat a control that built two deliberately altered copies and
compared them with `assert.deepEqual` ITSELF. Each control therefore proved that `assert.deepEqual` works,
which nothing doubted. With all three live comparisons weakened to compare the Python value with ITSELF, the
file exited 0 at 5 pass and 0 fail, both controls green. The remedy is structural rather than a stronger
assertion: extract each comparison into ONE function, have the live case call it, and have the control call
THE SAME function and require it to accept the real pair and refuse an altered copy — altered on the side a
hand transcription actually gets wrong, which is the authored copy and not the generated one. Re-armed
against the repaired file, the same weakening reddened BOTH controls. Add per-subject non-vacuity in the same
change, because two empty tables agree and an empty list equals an empty list.

Related: [[surprising-result-check-metric-identity]] (a surprising number is a defect signal first),
[[absence-needs-a-probe-that-could-see-presence]], [[verify-claims-against-artifacts]],
[[control-a-settle-detector-on-captured-output]], [[re-read-cannot-tell-wrong-from-acted-on]].
