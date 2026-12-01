---
name: a-fitting-container-reports-zero-headroom
description: scrollWidth minus clientWidth is 0 both when content exactly fits and when it fits with room to spare, so it can measure overflow but never headroom — sum the children's widths plus gaps against the container, and control any layout reading against the pre-change build
scope: global
metadata:
  type: feedback
---

`scrollWidth - clientWidth` answers one question only: **is this container overflowing right now?**
Once the content fits, `scrollWidth` collapses to the container's own width, so the difference reads 0 whether the margin is 1 pixel or 200.
Reading it as headroom turns a comfortable fit into an apparent knife-edge and invites a second, unnecessary tightening pass (measured 2026-11-29: a nav bar reported `spare: 0` twice while its real margin was 47 pixels with the webfont and 29 with the fallback).

**Measure headroom from the content, never from the container**: sum the children's `getBoundingClientRect().width`, add `gap * (n - 1)`, and subtract that from `clientWidth`.
That number is defined on both sides of the fit boundary, which is the whole point.

Take the reading in the **worst font that will render**, not just the loaded one.
A webfont page renders its fallback stack first, and the fallback is usually wider; override `font-family` on the subject, measure, and restore.
A margin that is positive only after the webfont arrives still shows a scrollbar on first paint.

Two neighbouring traps in the same family, both of which cost a round here:

- **A "did it wrap?" test over child `top` values** reports wrapping for two children of different heights sitting on one line under `align-items: center`. Compare the container's content height against its tallest child instead.
- **An element-escapes-its-frame count** depends entirely on whether the predicate accounts for CSS clipping. A bare `rect.right > frame.right` test returned 139 escapes on a page where a clipping-aware probe had returned 0 — and the same 139 on the unmodified build.

The general rule underneath all three: **before reading any layout number as evidence about your change, run the identical probe against the pre-change build and diff the two.**
A layout probe is the kind you write ninety seconds before you trust it, which is exactly the kind `[[absence-needs-a-probe-that-could-see-presence]]` warns about, and the control costs one `git show` into a scratch directory and a second local server.
Related: `[[a-control-must-match-the-probes-shape]]`.
