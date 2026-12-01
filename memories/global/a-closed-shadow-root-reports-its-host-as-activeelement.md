---
name: a-closed-shadow-root-reports-its-host-as-activeelement
description: Inside a closed shadow root, `document.activeElement` is always the HOST and never the focused inner element, so any "is my field already focused?" guard there is permanently true and keeps stealing the caret, and a test can only read the focus from the ROOT's own activeElement
scope: global
metadata:
  type: reference
---

A shadow root created with `mode: "closed"` hides its focus from the outer document.
`document.activeElement` reports the **host** element — the custom element itself — whatever is focused inside, and the inner element is never the answer.
`shadowRoot.activeElement` is the only place the real answer exists, and a closed root hands no one that root except the code that created it.

Two things follow, and the first is a defect class rather than a testing inconvenience.

A guard of the shape `if (doc.activeElement !== field) field.focus()` inside a closed root is **permanently true**, so it is not a "focus it once" guard at all: it focuses on every evaluation.
That is harmless in a render that happens once and a live defect in one that repeats.
A surface redrawn from a media element's `timeupdate` runs it several times a second, so a person who opens the field and then clicks anything else has the caret yanked back into the field continuously, and the code reads as if it had been careful.
Fix it by focusing on the **closed-to-open TRANSITION** — hold the previous open/closed state, or the previously open index, and focus only when it changed — rather than by asking who is focused now.
Where a current-focus test is genuinely wanted, it has to read the root's own `activeElement`.

A test of such a surface cannot see focus from the page either, so it needs a test-only handle that reads `shadowRoot.activeElement` from inside and returns something nameable, such as `tag.class`.
Without it an assertion about focus is an assertion about the host, which is true for every inner element at once and therefore pins nothing.
Measured in the your-extension-project your-project strip: restoring the `document.activeElement` comparison in either of two fields failed the browser row that reads the closed root's own `activeElement`, and failed nothing else in a 109-row browser suite.

