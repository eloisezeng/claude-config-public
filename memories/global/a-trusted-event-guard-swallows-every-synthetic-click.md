---
name: a-trusted-event-guard-swallows-every-synthetic-click
description: "a surface whose root refuses untrusted events makes element.click() report NO press — the control is found and clicked and nothing fires, so a bare null reads as a broken handler — so press with a REAL mouse at a box the harness reports from inside the root, answer a RECORD naming found/before/after instead of null, and keep the synthetic attempt as the case that pins the guard"
metadata:
  node_type: memory
  scope: global
  type: feedback
---

**The moment this fires is BEFORE you write a press helper, not when one reads nothing.** Grep the
module that DRAWS the control for the project's trusted-event guard (`onTrusted`, an `isTrusted`
check, a capture listener on the root) and write the real-mouse press from the start; this was
recorded once from your-extension-project's `page/offer.ts` and then rebuilt whole in `market/preview.ts`'s own
harness, which found the button, returned `true`, and emitted nothing — so the cost of reading
this only at debugging time is one full red gate per surface that adds a control.

A surface that draws into a page it does not own usually defends its own controls against the
page's scripts, and the cheapest defence is a capture-phase listener on its root that calls
`preventDefault()` and `stopImmediatePropagation()` on any event whose `isTrusted` is false.
your-extension-project's `makeHost` arms exactly that on every shadow root it creates.

The consequence is that `element.click()` from a test harness reaches no handler.
The element is found, the click is dispatched, and the product is working correctly when nothing
happens.

**A press helper that answers `null` for this cannot be debugged.** "No control was there to press"
and "the control was pressed and reported nothing" are different defects, and one `null` for both
sends the next reader into the surface's press handler, which did nothing wrong.
Answer a RECORD — `{found, press, before, after}` — so the failure names which of the two happened.
Measured on your-extension-project's offer: the bare `null` read as a broken handler for three cases, and
`{found: true, before: 0, after: 0}` named the cause on the first run.

**Press with a real mouse.** A closed shadow root means no Playwright locator can reach the control,
so the harness exposes the control's own `getBoundingClientRect()` centre and the spec calls
`page.mouse.click(x, y)`, which is a trusted event and is the production event path.

**Keep the synthetic attempt as a case of its own**, asserting that the product reports no press,
with a real-mouse press of the same control in the same row as the control.
Without that case the next seat rediscovers the guard as a bug.

Two other things follow. Press counts ACCUMULATE across a row, so assert `before: i, after: i + 1`
from the loop index rather than `0` and `1`, which makes "exactly one press per control" an
assertion rather than an accident. See also [[a-browser-ref-click-may-reach-no-handler]] and
[[a-disabled-control-swallows-the-click-that-would-test-its-guard]], which are the two sibling
causes of a press that reaches nothing.
