---
name: a-restore-path-lacks-the-gate-its-entry-point-has
description: a required NEGATIVE assertion reads as true by construction until you find the restore/resume path that reaches the surface without the gate the entry point carries — that path is the fixture, and it is also where the real defect lives
metadata:
  type: feedback
  scope: global
---

When a task demands a NEGATIVE assertion about a screen ("under this configuration the screen
exposes no X"), the first honest step is naming the mechanism that already makes it true. It is
usually a GATE on the entry point: the button that leads to the surface is not rendered in this
configuration, so the surface is unreachable and the absence is a tautology.

**Do not stop there, and do not implement the rule as written.** Enumerate every site that puts the
app on that surface, not just the one the dancer clicks. A RESTORE path — a stored job id resumed on
mount, a deep link, a session rehydrated from storage, a saved draft reopened — typically carries NO
gate, because it was written when the configuration it now has to respect did not exist, and because
its author was thinking about continuity rather than about eligibility. That path is simultaneously
the reachable DEFECT and the fixture the negative assertion needs.

Measured 2026-11-23: "under `tap-only` the refusal screen exposes no record-again action" read as
true by construction, since `captureEnabled` gates the menu's capture button and the record-again
offer lives only on the capture view. The stored-job resume effect set the view to `capture` with no
mode gate at all, so a pass begun under `capture+tap` landed its refusal there after the operator
retired capture — a button calling `startCapture` on a deployment with no capture route. The rule
was a real claim, and the mutant removing the withholding died on exactly that fixture.

**Why:** a gate on an entry point is a claim about ONE route, and reachability is a property of the
whole graph. The configuration flip that makes the rule interesting is also the thing that leaves a
half-finished session behind, so the restore path is where the two meet.

**How to apply:** grep every assignment of the view/route/screen state, not the handler the user
touches, and check each one for the gate; pick the ungated one as the fixture. Withhold the offending
affordance rather than demoting it, reusing the entry point's OWN predicate so one policy sits at two
sites. And pair every absence assertion with a POSITIVE one naming the surface's own identity — its
sentence, its id — because "no X button" is equally true of a screen that never rendered
([[a-presence-assertion-passes-on-the-apps-own-fallback]] inverted).

Related: [[a-rule-that-is-already-true-by-construction-hides-its-defect-upstream]] ·
[[absence-needs-a-probe-that-could-see-presence]] ·
[[supplying-a-missing-precondition-makes-negative-assertions-real]] ·
[[one-shared-component-decides-a-policy-for-every-caller]].
