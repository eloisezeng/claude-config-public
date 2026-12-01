---
name: a-fixture-repair-must-land-where-the-reader-runs
description: "a new rule that starts reading a precondition breaks every fixture that never set it; repair it with ONE fail-closed helper reading the fixture's own input, and expect a minority of readers to run at BOOT where no post-boot mutation reaches"
metadata:
  node_type: memory
  scope: global
  type: feedback
  originSessionId: d6c81470-884e-4a54-8be1-499bb9f800fd
  modified: 2026-11-12T04:28:33.335Z
---

When a change makes a precondition load-bearing that nothing read before, the fixtures that never set it all fail at once — and they fail as the PRODUCT looking broken, so the repair is a fixture repair and the direction must be settled in writing before the first edit.

Repair it as ONE helper, and give the helper three properties.
It READS THE FIXTURE'S OWN INPUT rather than taking a restated list, because a restated list is a second copy of the fixture's state and the member that disagrees is the one that silently stops working.
It FAILS CLOSED on every degenerate input — nothing to do, a name the world does not carry, a target not yet initialised — because a helper whose job is to unlock an assertion must never report success having done nothing: the assertion is then read as being about the product.
Its risky options are OPT-IN BY WHICH WAY THE MISTAKE FAILS, not by taste: pick the default whose omission is loud and names the row, over the one whose presence quietly destroys a one-shot state.

**Then ask WHEN each reader runs, not only what it reads.** A mutation applied after start-up cannot reach a pass that runs DURING start-up, and that pass is invisible to every recomputable total — it shows up only where the assertion is about a one-shot (a message naming what was dropped, a migration's own report). Those sites need the precondition present in the data the program BOOTS with, which is a different injection point, so enumerate the boot-time readers before choosing one mutation point for all of them.

Expect the sweep to expose a SECOND defect of the same shape: a fixture that fabricated the value in the wrong SHAPE was equally invisible while nothing read it — see [[a-test-fixture-may-not-invent-a-payloads-field-names]].

Measured 2026-11-11 (your-university_scheduler, T11a): 20 fixtures planned courses into a term the registrar does not list them in, 459 of 1,349 courses listed in that term, one shared module plus 20 small edits took the suite from 32 failing files to the baseline 12 with 4,391 → 5,050 passing assertions; the fail-closed guard fired on 8 real sites; 2 of the 20 needed the boot-time injection point; and one fixture's invented course carried `terms: ["FA"]` where the real shape is `terms: { FA: { sections } }`, so it was unavailable in every term. Related: [[enumerate-the-transforms-between-authoring-and-use]], [[fix-the-class-not-the-reported-instance]].
