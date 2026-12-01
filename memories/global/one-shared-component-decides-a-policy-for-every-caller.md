---
name: one-shared-component-decides-a-policy-for-every-caller
description: Replacing N hand-rolled copies with one component silently imposes ONE policy on all N, and the caller that wanted the opposite usually wrote its dissent in its own stylesheet, not in any code the change touches
scope: global
metadata:
  type: feedback
---

Folding N hand-rolled copies into one shared component looks like deduplication and is actually a
POLICY decision taken on behalf of every call site at once.
At least one caller normally wanted the opposite policy, and its dissent is written where the
change you are making never looks: in that caller's OWN stylesheet override, beside the element,
in prose.
A typecheck cannot see it, the tests do not reach it, and a reviewer who starts from the new
component cannot either — the component reads as correct, because it is, for the sites you had in
mind.

So before adopting one implementation at several sites, open each site's OWN overrides and read
what they say the element does there.
Then make the differing policy a REQUIRED parameter rather than a default, because that is what
turns the compiler into the census: every call site fails at once and each one has to state its
answer, where a default lets the sites you did not think about inherit the answer you did think
about.
Expect the repair to have TWO halves — the component's behaviour and the stylesheet's — and
neither to work alone.

Measured 2026-11-17 (your-web-app `ui-polish-2026-11-16`): one `TitleChips` component replaced three
hand-rolled award strips under a measured one-line rule.
The podium step's own stylesheet had said `height: auto`, `white-space: normal` and a `row-gap`
since before the branch, with a comment reading "A title on a step WRAPS to a second centred line
rather than being cut: a third of a 390px board is 114px, and 'Walking Dictionary' is wider than
that".
The one-line count came out ZERO for that 131px title in that 114px column, so the winner's step
drew no award at all — through a green typecheck, a green unit suite and a review round.
A required `layout` prop then named all three call sites in one `tsc` run.
The second half was invisible until the first was fixed: the SHARED rule had become
`flex-wrap: nowrap`, which the podium override never reset, so a player holding two awards would
still have overflowed the column.

Related: [[a-codebase-may-have-rejected-your-fix-in-writing]] ·
[[a-shared-choke-point-cannot-carry-a-bare-refusal]] ·
[[encode-the-invariant-in-the-shape-not-another-guard]]
