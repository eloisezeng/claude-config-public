---
name: a-codebase-may-have-rejected-your-fix-in-writing
description: Before proposing a fix, grep for whether the codebase already documents rejecting that approach — a docblock saying "we stopped doing X because Y" is a decision record your diagnosis has not read.
metadata:
  type: feedback
  scope: global
---

A diagnosis that names the minimal fix must first check whether the codebase has already REJECTED
that fix in writing. The rejection does not live in the file you are fixing; it lives in the sibling
that took the decision, as a docblock explaining why the obvious approach was abandoned. So the
grep is for the MECHANISM you are about to recommend, across the tree, not for the file you are in.

**Why:** reading the broken file tells you what it does, never what the project already tried. A
prose decision record is invisible to the typecheck, to the tests and to a reviewer who starts from
the symptom, so the rejected approach reads as the obvious fix right up until a second reader finds
the docblock. Recommending it then reintroduces exactly the defect that docblock exists to prevent,
with the authority of a measured diagnosis behind it (measured 2026-10-17: a root-cause note for a
signed-in-treated-as-signed-out bug recommended reading identity from the browser session hook,
while `idea-details-view.ts:43-49` recorded that the component had DELIBERATELY stopped reading that
hook because on a server-rendered page the browser's answer can disagree with the one the server
already rendered for — an independent reviewer found it, not the three code reads that preceded it).

The rejection may also live in a dated PLAN rather than in a code comment, and then the only thing
pointing at it is a TEST TITLE. A new rule can make an old FIXED behaviour read exactly like a bug:
the behaviour disagrees with the grid, the fix is obvious, the tests go green, and the suite then
reddens somewhere else with titles naming an item number. Those reds are not stale expectations and
they are not pinning a bug — they are pinning the USER'S OWN DECISION, which is the inverse of
before touching it, and then by grepping `docs/` for the item number it names (measured 2026-11-17: a
spoken count-in spoke a fixed "5, 6, 7, 8" into a beat the strip called "5"; the grid-derived fix was
written, measured and reverted on finding that a June plan task had DELETED a grid-derived numbering
to put the fixed sequence in, replacing a test asserting `[3,4,5,6]` with one asserting `[5,6,7,8]`,
on the stated ground that a teacher's pre-roll is a cue and not a reading of the music). A spec
written by a later arc does not outrank it, and a spec clause predicting "no code change expected" is
a CLAIM: when the measurement contradicts it, the FACT is the finding and the DIRECTION is the user's
to choose — put it to her once with the measured alternative, and correct the spec to record why in
the same round.

A BRIEF can prescribe the rejected approach too, which is worse than a diagnosis doing it, because
a handoff file reads as settled ground rather than as somebody's reasoning. The rejection then sits
in the SCHEMA of the very table the brief told you to write a row into, recorded for a DIFFERENT
call that asked the same question first, so neither the brief's name for the table nor the row you
are adding appears anywhere near it. Read the schema's own comments before adding a column or a row
on a brief's say-so, and expect the prior decision to name a sibling rather than your case
(measured 2026-11-30: a brief said an observation's charge "must INSERT the counting row" into
`request_record`, whose four NOT NULL columns an observation cannot fill and whose key needs a
request id the call does not carry; the comment above that table's own `SCHEMA_V2` recorded it being
rejected for `publish` on exactly those grounds, and the remedy there — a table of its own — was the
remedy here). The brief is not wrong about the REQUIREMENT, only about the home: implement the
requirement the way the tree already decided, and record both the refused cheap answers in the
commit, since widening a shared table's columns to nullable rewrites what its existing rows MEAN for
every reader and filling them with empty values is the invention the earlier decision declined.

**How to apply:** for every fix you propose, grep the tree for the API or pattern you are
recommending and read any comment that mentions dropping, replacing or no longer using it; a hit is
an adjudication you must answer in writing, not a note. Treat "the server already has this value"
the same way: it is a claim about ONE route, so check it per surface — the same sentence was true for
identity and false for titles, because the list route returned ids only. Related:
[[verify-claims-against-artifacts]] · [[codex-parallel-lenses-beat-serial-rounds]] ·
[[the-product-may-already-own-the-write-path]]
