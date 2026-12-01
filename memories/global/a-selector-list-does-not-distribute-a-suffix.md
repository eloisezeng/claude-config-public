---
name: a-selector-list-does-not-distribute-a-suffix
description: "appending to a comma-separated CSS selector binds to the LAST member only, so `a, b[mark]` asks for every a OR a marked b and counts unmarked nodes unconditionally — test the extra condition PER ELEMENT in the callback, and read a red that disagrees with a direct probe as the selector's shape, not the product's"
metadata:
  node_type: memory
  scope: global
  type: reference
---

A CSS selector LIST is a list of independent selectors, so anything appended to it binds to the
LAST member alone. Interpolating a condition onto a reusable selector constant therefore silently
drops it for every other member:

    `${APPLIED}[${mark}]`  with  APPLIED = "your-extension-project-filter-bar, your-extension-project-hover-card"
    reads as:  your-extension-project-filter-bar  OR  your-extension-project-hover-card[data-mark]

The first member now matches unconditionally. In a test that counts "how many nodes still carry my
mark", that returns a non-zero count for a page whose marks have ALL been removed, so the
assertion reds against a product doing exactly the right thing. Measured 2026-11-30: a browser row
asserting a rollback removed its marked nodes read 1 instead of 0, and a direct probe printing each
element's tag and `hasAttribute` showed every mark correctly gone.

**Query the list and test the extra condition per element**, which is also how a probe naturally
writes it:

    [...document.querySelectorAll(selector)].filter((e) => e.hasAttribute(attribute)).length

The general tell: when a hand-written probe and the assertion disagree about the same page, suspect
the assertion's SELECTOR before the product, because the probe usually filters in script where the
assertion filters in the selector string. The same trap takes `:not()` suffixes, class suffixes and
`:nth-child` appended to a list.

Related: [[absence-needs-a-probe-that-could-see-presence]] ·
[[a-control-must-match-the-probes-shape]]
