---
name: filtering-a-collection-whose-index-escapes-mis-targets-every-later-member
description: "A finding that says \"exclude the rows where P is false\" prescribes a FILTER, and at any site whose index leaves the collection — pushed onto a derived object, added to a set of positions, closed over by a renderer — filtering renumbers and silently re-targets every later member onto the wrong subject; skip per member instead, and the enumeration of such sites is what the finding's single-join-point claim hides"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

A review finding of the form "each of these readers must exclude the rows where `P` is false" names a real fact and prescribes **a filter**.
At a site whose INDEX escapes the collection, a filter is itself a defect, and a loud one that no type checker and no count-based test can see.

The shape to look for is an index that leaves the loop:

- `coll.forEach((item, i) => ... push({ i, ... }))`, with a later pass reading `original[i]` to recover the member
- a double loop adding `i`/`j` to a `Set` of positions that a renderer then tests per member
- any derived object that carries a position rather than the member itself

Filter the array and those indices renumber while every consumer still indexes the UNFILTERED original, so each later member's tooltip, click target, mark or label lands on the wrong subject.
The symptom is not an exception and not a wrong count: it is correct-looking output attached to the wrong thing, which is why a test asserting "the excluded member contributes nothing" passes while the defect ships.

The remedy is the one the file almost always already uses for a member it declines to draw: an early `return`/`continue` **on the member**, beside the existing guard, leaving the collection its original length.
Only a site that carries no index anywhere — typically a `.some()`/`.every()` answering yes-or-no about something outside the collection — may take a filtered list, and those sites should read ONE shared derived accessor rather than a second copy of the predicate.

Two further rules this produced:

1. **Enumerate the sites before accepting the remedy.** The finding that prescribed the filter also asserted a single join point; measuring the readers (`grep` the helper the comparison calls) found four surfaces where the document claimed one, and the two that cannot be filtered were among them. A "put the gate at the one choke point" claim decides LOCATION and silently also decides SHAPE — see `[[a-shared-choke-point-cannot-carry-a-bare-refusal]]`.
2. **Order is load-bearing in the test.** Place the excluded member BEFORE a kept one in the stored order: that is the only arrangement in which a filtering implementation mis-indexes rather than merely under-counting, so a fixture built in the natural order passes for both implementations.

Measured 2026-11-25, your-university_scheduler: a spec said one `blockSels` list covered "the grid and both inline overlap tests"; the code had four conflict surfaces, and two of them (`blockSels.forEach((s, selIdx) =>` with `sels[selIdx]` read back, and a double loop adding `i`/`j` to a `conflicts` set) carried an index out, so the finding's own recommendation would have moved every later block's tooltip onto the wrong course.

Related: `[[a-guard-must-read-the-value-the-crash-read]]`, `[[encode-the-invariant-in-the-shape-not-another-guard]]`, `[[fix-the-class-not-the-reported-instance]]`.
