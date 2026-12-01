---
name: content-appended-outside-a-components-root-inherits-its-height
description: Markup appended as a sibling AFTER a client-rendered component's root is positioned by that root's BOX, so a root pinned to the viewport while its page overflows paints the page straight over your block — and every presence, text, clipping and horizontal-overflow assertion stays green
scope: global
metadata:
  type: feedback
---

Placing static markup outside a client-rendered component's tags is a sound way to keep a runtime from adopting it.
**It also hands that component's root the job of deciding where your markup starts, and the root's BOX is what decides, not the page inside it.**
A root pinned to the viewport (`height: 100%` against a full-height body) while its content overflows visibly puts your block at the bottom of the VIEWPORT, and the page paints over it.
The overlap is exactly `root.scrollHeight - root.getBoundingClientRect().height`, and it grows with the page.

Measured 2026-11-10 on a shipped page: 741 px of overlap at 390 px wide — a heading and three sentences painted across five cards, unreadable — and 64 px at 1440 px.
The rule doing it was injected by a vendored runtime and appears in no file of the repository, so nothing in the tree could be edited to remove it.

**The whole class is invisible to presence-shaped assertions.** The block is in the document, `toBeVisible()` passes, no element clips, no text is missing, the copy is right and there is no horizontal page scroll.
An 80-test end-to-end sweep at two viewports, a 31,000-test unit suite and a five-lens review panel all read green over it.
The spec's own comment had even named the risk — "it sits after the component, so a layout fault puts it off the side of the page while every byte-level check reads green" — and then measured only the horizontal axis.
**Writing down a risk is not measuring it; an axis you did not assert is an axis with no guard.**

So:

- Assert the RELATIONSHIP, never only the element: the appended block's document top at or below the root's CONTENT bottom (`rootTop + root.scrollHeight`), at every guarded width.
- Fix it by letting the root grow (`height: auto; min-height: 100%` keeps the full-viewport floor), written at a HIGHER specificity than the vendored rule rather than relying on document order — a runtime appends its own stylesheet whenever it likes.
- Keep the guard on the ARTIFACT and not the stylesheet, so it still fails if a re-vendor renames the root's id and the override silently matches nothing — `[[a-mention-is-not-a-property]]`.
- Prove it arms before believing it: strike the declarations on a COPY and read the failure's own numbers back.

The general form: **whenever you append to a container you do not own, the geometry is a contract with that container, and "present and visible" is not "readable".**
Look at the rendered page, at every width you claim to support — `[[verify-claims-against-artifacts]]`.
