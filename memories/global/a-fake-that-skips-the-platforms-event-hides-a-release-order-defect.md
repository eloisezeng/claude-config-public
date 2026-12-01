---
name: a-fake-that-skips-the-platforms-event-hides-a-release-order-defect
description: where your code writes a property the platform reports as an event AND listens for that event to defend the write, your own restore is an event your own listener receives, so the unbind-before-restore order is load-bearing and a plain-property fake makes the mutant for it unobservable
metadata:
  type: feedback
scope: global
---

When you write a property the platform itself announces as an event — `muted` fires
`volumechange`, `scrollTop` fires `scroll`, `value` fires `input`, a class change feeds a
`MutationObserver` — and you ALSO listen for that event to defend your write against a
settings layer that re-asserts (`[[a-settings-layer-reasserts-on-the-elements-own-events]]`),
then your own cleanup write is an event your own listener receives.

That makes the release ORDER load-bearing: unbind FIRST, then restore. The other order
re-applies your value through your own listener and hands the user back the state you promised
to give up, with the feature looking correct for the whole time it is held.

A hand-written fake element almost always carries the property as a plain field, so it never
fires the event, and the mutant that swaps the two release lines is UNOBSERVABLE — it reads as
a green suite rather than as a weak one. Do not file that survivor as "the property cannot be
seen": the property is real in the browser and only the fixture is deaf. Teach the fake to fire
the event on an ACTUAL change, the way the platform does, and re-arm.

Measured 2026-11-30 (your-extension-project exercise extension, the mute): with a plain-property fake the
wrong-order mutant produced 0 failures; with the fake firing `volumechange` on a change it
produced 4. Six sibling mutants died either way, so only this one was hidden.

The matching rule for the write side: set your own held-flag BEFORE the write and bind the
listener AFTER it, which makes the setup order genuinely not load-bearing — a mutant swapping
those two survives, correctly, and that reason belongs in a comment at the line
(`[[a-surviving-mutant-may-mean-the-property-is-unobservable]]`).
