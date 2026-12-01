---
name: an-inherited-verbatim-port-claim-carries-its-own-count
description: A handoff saying a list was carried over verbatim states a COUNT that is itself unchecked, and a suite written from the copy ratifies whatever the port dropped
metadata:
  type: feedback
scope: global
---

A predecessor's note that a table was ported "verbatim, with its wording and its order" from a design,
spec or mockup is a CLAIM about two artifacts, and it usually arrives with a number attached. The
number is the part to re-measure, because the port is the only side you can see: every test you write
next is written from the copy, so a member the port dropped gets no row, no assertion and no diff
line, and the suite goes green ratifying the omission. The source is what the brief said to carry.

Count both sides against the SOURCE before writing one test against the copy, and reconcile the
difference by NAME rather than by total, classifying each member carried / deliberately dropped with
its reason / missing. Expect the difference to run BOTH ways: a port also ADDS members the source never
had, and those are the ones a total hides, because one addition and one omission net to the right
count.

**Why:** the suite is the thing that would otherwise have closed the gap, and it inherits the gap
instead.

**How to apply:** extract the source's list mechanically (`git show <ref>:<path> | grep -n '<field>:'`),
diff the key sets, and for each difference say in writing whether the brief's own instruction covers
it. A member the brief told you to carry and that the target platform CAN deliver is in scope and gets
implemented in that change, not recorded as a gap.

Measured 2026-11-28: a handoff stated "the mockup's 9 FEATURES and 20 SETTINGS verbatim". The nine
features matched. The settings were **19**, not 20: two members were absent (`notevalue`, `clickfix`),
one member's option list had lost its third option, and one member the mockup never had been added —
so a count of the port alone was off by one while three members were wrong. All three absences were
deliverable on the target platform with no server and no new permission.

See [[an-inherited-environment-fact-is-a-stale-measurement]] ·
[[replacing-a-list-with-a-glob-changes-the-set]] · [[counting-a-set-is-not-classifying-it]].
