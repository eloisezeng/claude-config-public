---
name: a-second-surface-drawn-into-a-host-page-inherits-the-firsts-stacking-debt
description: A z-index that lets one injected element coexist with a host page is a debt every later element owes, and only a real browser's hit-test can collect it
metadata:
  type: feedback
scope: global
---

When your code draws into a page you do not own — a browser extension in a video player, a widget in a customer's site, a plugin's panel in an editor — the first element you add gets a stacking order chosen against the host's own elements, and that choice is a PROPERTY OF THE HOST, not of that element.
Every surface added later owes the same debt, and nothing collects it: the typecheck cannot see paint, a simulated DOM does no layout and no hit-testing, and the element still draws, still reads correctly, still has a perfect bounding box.
What it does not do is take clicks.

Measured 2026-11-29 in headless Chrome 159, on a YouTube extension whose strip declared `z-index: OVERLAY_Z_INDEX` (60, chosen because YouTube's own control bar is 59): the message card, the settings menu and the webcam pane declared no order at all.
The card's Dismiss button drew at 820,489 44x44 and `document.elementFromPoint` at its centre answered `div.ytp-chrome-controls`; the click timed out after 5 s with the card still on screen.
The menu's own checkbox answered the page's `<video>`.
Three of the extension's four surfaces were unusable, 301 node tests read green, and the product had been reviewed by a panel.

So: press every control you add in a REAL browser, and let the hit test name the element on top (`elementFromPoint` at the control's centre, plus whether that element is the control itself) — a click that merely "times out" tells you nothing about why.
Fix it as a CLASS at the shared constant, never per surface, and pin the rule over a set DERIVED from the host container — every child it holds that carries your marker — with a non-vacuity check that each surface was really drawn, so the surface someone adds next is covered without the test being edited.
