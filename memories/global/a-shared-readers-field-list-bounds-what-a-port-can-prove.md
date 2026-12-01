---
name: a-shared-readers-field-list-bounds-what-a-port-can-prove
description: A comparison that reads both sides through one closed record can only ever compare that record's fields, so the very declarations a rule was PORTED FOR are routinely outside it and the port reads green over its own point — census the ported declarations against the reader's field list, and a pseudo-element has no element for any selector to reach
scope: global
metadata:
  type: feedback
---

A good comparison reads both halves through ONE extraction body, so neither side can be read differently from the other.
That closure is also a scope limit, and it is silent.

**The fields a shared reader carries are a decision somebody made for an earlier comparison, not a description of what the rule under test is about.**
A record of `width`, `height`, `padding`, `backgroundColor`, `color`, `border*`, `font*`, `position`, `display`, `visibility`, `opacity` and `text` sounds exhaustive and is not: the declarations a heading was ported for can be `letter-spacing` and `text-transform`, and nothing in the record sees either.
Every fact the reader DOES return then agrees, the case passes, and a heading that lost its tracking and its upper case reads as an ordinary line with a green test beside it.

**A pseudo-element is worse than absent from the record: it has no element, so no selector reaches it and no amount of widening the record helps.**
A step list's bullet, a decoration's ink, a counter's marker — each is drawn by `::before` or `::after` and is invisible to any reader that resolves an element first.

So before asserting a port against its reference, census the ported DECLARATIONS against the reader's field list and name the difference.
For the properties outside it, add ONE body that both halves call with the same property list, rather than widening the shared record — widening it widens every row of every comparison at once, which belongs to whoever owns the reader.
Read a pseudo-element with `getComputedStyle(el, "::before")` through that same body.

Prove each new assertion with a mutant that strips exactly the ported declaration, and require the kill to name ONE case: a mutant on the tracking must redden the heading case and nothing else.

Measured 2026-11-30, your-extension-project's first-time setup panel: eight parts ported by hand from the approved mockup and asserted by nothing.
The shared `SurfaceFacts` reader held sixteen fields and neither of the two the headings existed for; the step list's 7px bullet was a `::before` with no element at all.
Four mutants — the heading losing `letter-spacing`/`text-transform`, the bullet going 7px to 9px, the quiet link losing its underline, the note losing its paper fill — each killed exactly one named case once the extra body existed, and the first two could not have been killed at all through the shared record.
