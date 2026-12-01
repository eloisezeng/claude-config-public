---
name: a-mutation-harnesss-nonzero-baseline-names-unobservable-rows
description: a mutation harness whose DISARMED baseline is not fully green has rows that fail armed and disarmed alike, so they are unobservable in every case it will ever run, and the count gets inherited as a known artifact instead of being fixed
scope: global
metadata:
  type: feedback
---

A copy-based mutation harness prints a DISARMED baseline before each arm. When that baseline is not
**fully green**, every failing row is UNOBSERVABLE: it fails armed and disarmed alike, so no mutant
can ever be killed by it, and the harness still prints a plausible table. The dangerous part is what
happens to the number. A seat measures it once, writes "the known copy-condition artifacts, `6
failed, 685 passed`" into its progress notes, and the next five seats inherit that sentence and read
past the same six rows. Nobody is wrong at any step and the coverage is simply gone.

**The usual cause is LAYOUT, not content.** `rsync`ing `pkg/app`, `pkg/tests` and `pkg/conftest.py`
into the case root gives the copy every file and a different SHAPE, so any path a test derives from a
DISCOVERED root — a helper that walks up for `.git` and then reads
`REPOSITORY_ROOT / "pkg/tests/fixtures"` — resolves to a path that does not exist. Reproduce the
repository's own layout instead (`rsync` into `$dir/pkg/`, `git init` at `$dir`, run the suite from
`$dir/pkg`), and require the baseline to read zero failures before any arm is believed.

**A landed, self-verified arm can still be MIS-AIMED, and that reads as SURVIVED.** An arm that
asserts its own edit is present proves the bytes moved, never that the effect reaches the subject:
one mutant derived its holes from `MAX_GAP_RATIO * median(diff(beats))`, and on the real grid the
median was the second piece's long interval, so the threshold sat above the hole, the mutant bridged
nothing and the note it was meant to move was untouched. Before recording a SURVIVED, compute what
the mutant's own expression yields on the fixture under test; re-aim it at something unconditional
(the single largest interval, the one named index) rather than at a derived threshold.

Measured 2026-11-25 (your-project, per-piece-steadiness arc): the layout repair took the baseline from
`6 failed, 685 passed` to `599 passed`, zero failures, for the first time in an eight-task arc, and
the six rows that had been called artifacts were the corpus completeness control and five cut rows —
exactly the rows a tracked-grid mutant would have needed.
`[[a-mutant-must-arm-where-the-consumer-reads]]` ·
`[[a-copy-dir-mutation-harness-cannot-arm-a-transitive-consumer]]` ·
`[[a-mutant-batterys-survived-may-be-its-own-criterion]]` ·
`[[an-inherited-environment-fact-is-a-stale-measurement]]`

**A THIRD cause of a red baseline, distinct from a stale copy list and from genuinely unobservable
rows: the copy is complete by its own list and still sits in the wrong WORLD.** Measured 2026-12-01
in your-extension-project: a battery copied `examples/exercise/` faithfully, and 49 of its 551 tests failed, because
`test/constants.test.js` and its siblings read `../../docs/mockups/exercise-timer` — a path that
exists beside the real directory and nowhere beside a copy. Nothing in the copied directory is
missing; what is missing is everything AROUND it, and a subject reaching out through `../../` is
invisible to any list of what to copy in. The repair is structural rather than another entry on a
list: build the copy as a repository ROOT in which every top-level entry is a symlink back to the
real one and only the subject is a writable copy, so the ambient world is identical by construction
and the only thing that can differ is the mutant. Assert the baseline green and REFUSE to arm
anything otherwise, in the battery itself, rather than reading its first report and reasoning about
which failures to discount.
