---
name: a-disabled-control-swallows-the-click-that-would-test-its-guard
description: A test that clicks a control after it has become disabled exercises the browser's own refusal, never the handler's guard, so the guard's mutant survives — click inside the live window and assert the control was enabled when you did
metadata:
  type: feedback
  scope: global
---

A guard inside a handler and a `disabled` attribute on its control are two refusals, and a test can
only see one of them at a time.
Click the control after it has gone disabled and the browser drops the event before the handler runs:
the test passes, the product is correct, and the handler's own guard was never executed.
A mutant that deletes that guard therefore survives, which reads as a weak assertion rather than as
what it is — a test aimed at the wrong refusal.

Write such a test the other way round.
Arrange the state the guard refuses, assert the control is still **enabled** at that moment, click it
in that live window, and assert the refusal's own observable (nothing recorded, no call made).
Then let the control go disabled and assert that separately, as the second refusal it is.

Measured 2026-11-20 on a screen whose Tap button is disabled while the song is not audible: the
buffering case waited for the button to go grey and then clicked it, so both per-site mutants (the
tap handler's guard and the spacebar handler's) survived. Re-ordering the case to click while
`disabled` was still `false` killed both.
