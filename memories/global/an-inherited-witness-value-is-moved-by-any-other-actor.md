---
name: an-inherited-witness-value-is-moved-by-any-other-actor
description: A handed-forward deploy witness stated as a VALUE ("the live token must stay d98abe4d3f") is a prediction about a derived artifact that any other actor can move, so a sibling's merge turns a correct no-op change into an apparent failure — state the witness as a RELATION and re-read the baseline from production at act time.
metadata:
  type: feedback
  scope: global
---

A predecessor who writes "after your merge the live `?v=` token must still read `d98abe4d3f`" has
handed you two different things wearing one sentence: the RELATION that matters (my change moves no
served file, so the served identity must be unchanged) and a VALUE that merely happened to express
it on the day it was written. The value is a prediction about an artifact DERIVED from a whole
directory, so every other actor who touches any input moves it. Keep the relation, re-read the
baseline from production immediately before you act, and never assert the inherited constant.

**Why:** the failure is silent in the dangerous direction. A sibling session merged a change under
`public/`, its own deploy re-derived the token to `c47930155d`, and the inherited witness then
described a value that nothing would ever produce again — so asserting it would have reported a
FAILURE for a change that touches no served file at all, and the obvious next move is to go hunting
in your own diff, which contains nothing to find (measured 2026-11-29: the brief's witness named
`d98abe4d3f`; production served `c47930155d` before my merge and `c47930155d` after it, which is the
correct no-op witness, and the inherited constant was invalidated by somebody else's deploy).

The same sentence also hides the second half of this class: `main` moving under an open pull request
retires that pull request's green checks, because they were computed against a base that no longer
exists. The repair is to merge the new base in, re-run the WHOLE suite on the merged tree, and close
the "head merged equals head reviewed" gate by measuring executable identity — my merge delta
against the reviewed head was byte-identical to the sibling's own already-reviewed delta, with a
one-token mutant of that diff as the comparator's control — rather than by buying another review
round, which only moves the gate again.

**How to apply:** when you inherit a witness, first ask what it is derived FROM and who else can
write those inputs. Where the answer is "any sibling", convert it: read the baseline yourself just
before the irreversible step, record it beside the inherited value, and assert the relation. When
you WRITE a witness for a successor, write the relation and name the measurement that establishes
the baseline, never the value alone. Related: [[an-inherited-environment-fact-is-a-stale-measurement]],
[[a-reused-stamp-is-an-identity-only-of-what-it-derives-from]],
[[close-the-reviewed-head-gate-by-measuring-identity]], [[merge-clean-is-not-merge-correct]].
