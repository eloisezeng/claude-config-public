---
name: an-inherited-environment-fact-is-a-stale-measurement
description: A handoff's "environment facts (measured <date>)" block — and its "this has not shipped yet" — is the predecessor's reading, so re-run any of it you are about to repeat in a deliverable or build on, otherwise you publish their stale measurement under your name or rebuild shipped work.
metadata:
  type: feedback
  scope: global
---

Every line in a brief's environment block is a MEASUREMENT with an author and a timestamp, never a
constant. Re-run any of it that reaches an outward-facing deliverable, and re-run it before quoting
it back to the user. The cost of not doing so is asymmetric: the claim arrives with your name on it,
and the reader is usually the one person who can disprove it in one click.

**Why:** a handoff's environment facts read as settled ground truth because they are stated as
facts, in the imperative register of the rest of the brief, often with a "measured <date>" stamp
that makes them feel checked. Nothing in them is self-checking, and a successor's reflex is to build
ON them rather than TEST them, so a wrong one propagates into every deliverable the lane produces
(measured 2026-10-17: a brief said "production, staging and the sandbox answer 403 from this
machine"; production actually answered 200, serving a "Coming soon" holding page on every path,
while only staging was refused — the conclusion drawn from it happened to hold, but a published
report told an external stakeholder that a site he could load himself was refusing us).

**How to apply:** before repeating an inherited access, reachability, credential or version fact,
run the one command that settles it, and expect the real picture to be composite rather than
uniform — "all three are refused" collapsed into one refused host, one host serving a placeholder,
and a working VPN. State which reason applies to which host. When the predecessor's claim proves
wrong, correct the deliverable in place and record the measurement in the lane, including the part
of their claim that held.

The most expensive member of this class is the inherited NEGATIVE: "nothing has shipped from this
yet", which buys a whole duplicate arc rather than one wrong sentence. An absence claim needs a
probe that could see presence, and a word-grep over PR titles is not one — so settle it in the
ARTIFACT (does the file exist at `origin/main`? does the merged PR exist?) and read the brief's own
pointer document, which is where the refutation usually already is (measured 2026-10-29: a brief
said "no merged PR title mentions search as of 2026-10-28, but verify in code", and the lane it
pointed at recorded the whole arc SHIPPED six weeks earlier under PR #55, titled "Make *searching*
a department code…"; the right deliverable was not the build but a re-proof that the shipped
feature still worked on today's tree — 136 assertions and five live queries).

An inherited REPRODUCTION VERDICT is the same class wearing a reviewer's authority, and the
dangerous one is "NOT REPRODUCED", because a brief that hands you four confirmations and one
refutation reads as careful rather than as partial. It is a claim about the predecessor's SEARCH,
not about the artifact: re-settle it in the DATA before you drop the finding, since one group-by
over the live table is cheaper than the grep that failed. Expect the producer to be a COERCION
rather than a literal — a value no `git grep` for it can ever find, because nothing writes it
(measured 2026-11-12: a brief said a reviewer's "cadence_step 0 is used for counter messages" did
not reproduce, "no writer of step 0 was found; 0 is only the schema DEFAULT", and said to trust the
table; `SELECT cadence_step, COUNT(*) … GROUP BY 1` returned one live row at step 0, and the writer
was `Number(payload.cadenceStep ?? 0)` meeting a card type whose payload omits the field. Acting on
the inherited verdict would have shipped a page labelling a real negotiation reply a "follow-up").
A lane's own RE-MEASUREMENT is the hardest member to distrust, because it is fresh, it is dated, and
it was true when it was taken — and it expires at the rate its SUBJECT moves, which for
`origin/main` on a fanned-out repository is several times a day. Re-run it at YOUR base sha, and
read the note's own recurrence count as the prediction it is: a row whose comment records three
previous staleness repairs is telling you the fourth is live now, not that the class is handled
(measured 2026-12-01: a lane filed the day before said a mutation table's selftest exited 1 on one
stale anchor, and a sibling seat re-measured it as exiting 0 at `0bcb9e6` while deliberately
leaving the lane open for its structural half; forty minutes later, at `671c6387`, it exited 1
again with THREE rows arming nothing — the schema anchor for the fourth time — and a row that
arms nothing reports MISARMED rather than a verdict, so its mutant is not exercised at all). The
structural half of such a lane is what makes the instance stop recurring, so fix the instance and
land the gate in the same change rather than reporting the repair.

Related:
[[absence-needs-a-probe-that-could-see-presence]] · [[verify-claims-against-artifacts]] ·
[[fetch-before-you-diagnose]] · [[start-local-runs-from-a-saved-copy-of-live-settings]]
