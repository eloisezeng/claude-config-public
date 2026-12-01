---
name: a-family-gate-may-exempt-the-member-you-are-testing
description: Relocating a retired end-to-end test's discrimination onto "the rule" picks a SITE, and a rule applied to a family of ids is usually spelled twice — a shared gate that EXCLUDES your member by construction, and a per-member one that decides it
metadata:
  type: feedback
scope: global
---

When an end-to-end test demands a state no fixture can reach and you retire it, the honest remedy
is to move its discrimination onto the rule itself.
That decision names a BEHAVIOUR and silently also picks a SITE, and the site is the part that can
be wrong without anything going red.

**A rule over a family of ids is routinely spelled at two sites, and the one whose name matches the
concept may EXCLUDE the very member you are testing.**
A family usually owns an exclusion set — "these ids are handled by their own sweep" — so the shared
gate begins by `continue`-ing past them.
An assertion placed there is vacuous for your member for ever: it passes, it reads as coverage, and
no mutant anywhere can kill it, because the line never executes for that input.
This is the same shape as `[[an-exclusion-set-must-not-include-the-catch-all]]` seen from the
testing side, and `[[a-pure-decision-with-no-caller-passes-every-test]]` is its degenerate case.

Find the site by the DECIDING FIELD, not by the concept's name.
Grep every reader of the field the decision rests on (`isPF`, `isArchived`, `requiresGrades`) and
read what each one is deciding for; the count is usually small and the answer is usually not the
function whose name you would have guessed.
Measured on `your-university_scheduler` 2026-11-25: `advanced_hum` is in `HSS_SPECIFIC`, hence in
`HSS_BUCKETS`, and `requirementCandidates` skips every `HSS_BUCKETS` row — so its
`if (requiresGrades && isPF) continue;` line never speaks for Advanced Hum at all.
The gate that does is `pfBlocked: !!ev.isPF && (id === 'advanced_hum' || id === 'advanced_ss')`
inside `attributeCredits`, three thousand lines away, and seven `isPF` readers in one file
separated them.

Two cheap checks settle it before you write anything.
First, ship a CONTROL ARM that must CREDIT, differing from the refusal arm in exactly one input
value: a vacuous assertion's control is the half that fails loudly, and it costs one scenario.
Second, arm the mutant at the site you chose and require the new assertion to be its killer by
name; a mutant that nothing kills is telling you the line is unreachable for your fixture, not that
your test is weak — see `[[a-mutant-must-arm-where-the-consumer-reads]]`.

Ask also whether the composition is what was ever pinned.
Both ENDS of a decision chain are often covered — a unit test for the field's producer, another for
the renderer that reads the verdict — while the MIDDLE, the one function that turns the first into
the second, is covered only by the end-to-end test you are retiring.
Two green files at the ends do not pin the join, so state in the retirement comment which
composition moved and where it moved to, or the retirement is a silent coverage loss wearing a
cleanup's clothes.
