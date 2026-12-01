---
name: a-fixture-field-with-no-reader-places-nothing
description: A fixture that places world state through a DATA FIELD places nothing unless some reader consumes it; the symptom is an INVERSION that reads as a missing feature, so drive the real control and grep for the reader before believing the field.
metadata:
  type: feedback
scope: global
---

A test fixture places the world in one of two ways: by handing the subject a DATA FIELD, or by
driving the CONTROL a user drives. The field is the tempting one, because it is one line in an
object literal, and it is the one that can place nothing at all — a field no reader reads is inert,
and nothing in the type system, the typecheck or the test's own output says so.

The costly part is the SYMPTOM. The assertions do not fail as "this feature is missing"; they fail
as an INVERSION, because the fixture's two arms are now the same arm with different labels. One
assertion reads `false` where the feature's state should hold and `true` where it should not, which
is precisely the shape of a feature wired backwards. A whole group of failures then points at the
implementation that is in fact correct.

Settle it by MEASUREMENT before touching either side: grep the tree for a reader of the field
(`grep -rn '\.<field>'` across the component, library and route directories), and read the
initialiser that would otherwise seed it. A hard-coded default beside no reader is the answer: the
only producer of that state is the command, the control or the event, so the fixture must take that
route. Driving the control is also the stronger fixture, because it is the same dispatch the user's
own tap and the hotkey take.

The sibling trap is a fixture that places the world correctly and then acts through a path the
product deliberately closes: a global key handler that stands down while a modal owns the screen
makes every key press a test issues with that modal open a no-op, and the test opened the modal
only because the control it needed to reach lives inside it. Ask, for each action the fixture
takes, which reader consumes it — and if the answer is none, the assertion below it was measuring
the fixture.

Measured 2026-11-21: nine of a new test file's assertions failed on two instances of this. A
`mirrored: true` field on a lesson plan had no reader at all (the state's initialiser hard-coded
`false` and the only producer was the toggle command), and six notice assertions pressed a hotkey
with the settings panel open, which the key handler ignores by an earlier deliberate decision. Both
repairs were to the FIXTURE and no assertion was weakened.

Related: [[a-presence-assertion-passes-on-the-apps-own-fallback]],
[[an-expectation-composed-from-the-subject-cannot-see-its-defect]],
