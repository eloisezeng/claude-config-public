---
name: a-test-first-red-in-a-globbed-suite-reddens-every-sibling
description: A test-first task's test file, left in the directory a glob-driven suite runs, makes the WHOLE suite red for a module nobody has written yet — so park it outside the glob or finish the task
metadata:
  type: feedback
scope: global
---

Test-first discipline says write the test, observe the RED, then implement.
Where the suite's file set is DERIVED — a glob over `test_*`, a directory scan, a collector — that RED is not scoped to the new file.
The runner picks it up, it dies on an unresolvable import, and every sibling check's run is reported as a failure of the branch.
Measured: one parked `test_worker_d1_fake.mjs` would have made `agents/run_checks.sh` red with `ERR_MODULE_NOT_FOUND` for `./d1_fake.mjs`, in a suite whose other 120 checks were green.

**Why:** the red then ACCUSES the branch instead of naming the work.
A seat that inherits it reads a broken tree, and the cheap repair is to delete the test — which retires the specification the RED was written to carry.
A deliberately red branch handed forward is indistinguishable from a defect — `[[a-deliberately-red-branch-handed-forward-reads-as-a-defect]]`.

**How to apply:** finish the task inside the window if you can, so the commit carries test AND implementation.
If the window ends first, move the test file OUT of the globbed directory to a durable path, name that path in the handoff, and say the parking was deliberate and why.
Never commit it into the glob as a known red, and never leave it there uncommitted either: an untracked file in a scanned directory still runs.
Before parking, check what actually derives the set — a glob in CI and a hand-typed chain in `package.json` diverge on the developer's machine first — `[[replacing-a-list-with-a-glob-changes-the-set]]`.
