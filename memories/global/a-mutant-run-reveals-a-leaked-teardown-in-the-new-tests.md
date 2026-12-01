---
name: a-mutant-run-reveals-a-leaked-teardown-in-the-new-tests
description: A test unsubscribing on its last line leaks shared module state whenever it fails, so a mutant's failure list names tests that do not own the defect
metadata:
  type: feedback
scope: global
---

A test that registers against shared module state and unwinds on its OWN LAST LINE leaks that
registration every time it FAILS, because the failing assertion throws before the teardown line
runs. On a green suite this is invisible. It becomes visible only under a MUTANT, which is the one
run where the earlier test fails — and then it corrupts the very measurement the mutant was bought
for: the next test reads the leaked state, answers differently, and appears in the failure list for
a defect it does not own.

Measured: a mutant dropping one branch of a cross-tab `storage` listener should have failed exactly
one test. It failed two. The second was a listener-registration count, and it failed because the
first test's `unsubscribe()` never ran, leaving `listeners.size === 1`, which suppressed the
reference-counted `addEventListener` the second test was counting.

**Why:** a mutant battery's whole value is per-mutant attribution — "this mutant is killed by THAT
named test". A leaked teardown destroys attribution in exactly the runs you are paying to read, and
it reads as a second real finding rather than as instrument error.

**How to apply:** unwind every shared-state registration in `afterEach` (or a `finally`), never on
the test's last line, BEFORE arming any mutant against it. When a mutant's failure list is longer
than your prediction, suspect your own teardown before you believe the extra finding: re-run the
mutant with the earlier test skipped and see whether the extra failure survives. See also
[[a-surviving-mutant-may-mean-the-property-is-unobservable]] for the opposite direction, where a
property has no behavioural observable at all, and
[[per-file-isolation-hides-order-dependent-tests]].
