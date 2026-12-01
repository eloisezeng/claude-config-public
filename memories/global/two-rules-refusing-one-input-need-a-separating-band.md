---
name: two-rules-refusing-one-input-need-a-separating-band
description: When two independent rules can refuse the same input, a fixture outside the band where only the rule under test refuses asserts the OTHER rule twice and the one under test never — and the test survives a mutant that deletes the rule entirely
metadata:
  type: feedback
scope: global
---

When two independent rules can refuse the same input, a fixture must sit in the BAND WHERE ONLY THE
RULE UNDER TEST CAN REFUSE.
Outside that band the test asserts the other rule twice and the rule under test never, and it stays
green under a mutant that deletes the rule under test entirely — so the usual evidence (the test is
red without the code) never fires and the hole is invisible.

Derive the band before writing the fixture: list every rule that can refuse this input, read each
one's threshold out of the code, and pick a value strictly inside the gap.
State the band in a comment beside the fixture, because the next person's instinct is to reach for
an extreme value and an extreme value is almost always outside it.
Add the other direction on the SAME axis — one step the permissive side of the rule under test — so
the pair proves which rule decided.

Measured 2026-11-09: a general-mailbox policy refuses a company over 50 people, while the general
size bar refuses one over 200.
A card-sweep test seeded a 400-person company and PASSED under a mutant that made the address
verdict unconditionally sendable, because the 200 bar refused 400 anyway.
The only band in which the policy is the deciding rule is 51 to 200, so the fixture became 60, with
50 as the other direction.
The defect was found only because the mutant's surviving-test list was read item by item rather
than as a count.

Related: [[plan-assertions-need-reachable-alternatives]] (a fixture must make the wrong answer
reachable at all), [[a-filter-applied-twice-needs-a-disagreeing-fixture]] (ONE rule spelled at two
sites), [[a-surviving-mutant-may-mean-the-property-is-unobservable]] (read a survivor as evidence
about the test before calling it weak).
