---
name: a-denylist-only-holds-what-someone-typed
description: "a hand-maintained forbidden list can only contain what someone typed — derive the candidate set from the world, and control the derivation against the name it exists to catch"
metadata:
  type: feedback
  scope: global
---

A hand-maintained deny list is a record of what someone remembered.
It cannot contain the name nobody typed, and its "zero forbidden tokens survived" reads like a statement about safety while being a statement about that list.
Measured: a product codename reached the public mirror in 14 files — 11 memories, a skill, and a real CI workflow file disclosing a package path and its job names — because no rule named it.

**Why:** the failure is structural, not an oversight, so another careful pass adds another remembered name and closes nothing.
The repair is to DERIVE the candidate set from the world: here, the top-level tracked entry names of every local repo, with the discriminator that a name at the top level of ONE repo is that project's and a name in many repos is infrastructure.
That half needs no judgement at all.

**How to apply:**
- Derive, then subtract only what you can subtract MECHANICALLY (a dictionary, the publishing repo's own `git ls-files` vocabulary). A hole you can read beats a clever rule that removes a class you cannot see, so keep the leftover exclusions as an explicit measured list.
- Control every normalizing filter against the target itself. Mine deleted it: the codename was two short dictionary words joined, so an unbounded compound-splitting rule dismissed it as ordinary English and the scan read green. Bound such a rule (both halves >= 4 chars) and re-measure what it drops. A filter that removes exactly what you are hunting is not a tail-trimmer.
- Collect across every worktree but COUNT once per repository. Deduping made the set blind to the name; per-worktree counting made ~97 hits look like infrastructure — the same miss from both directions.
- Cut false positives with derived vocabulary, not by relaxing the rule: 830 hits (631 of them one word) is a guard that gets switched off.
- Expect the guard to catch its own docstring, and reword the docstring rather than widen the rule.
- Fail CLOSED on every incomplete-scan path, including an EMPTY derived set — a scan that can hit nothing is not a scan — and pin it with a planted name plus a PARTIAL mutant.

Related: [[a-token-sanitizer-cannot-see-a-topic-leak]] · [[absence-needs-a-probe-that-could-see-presence]] · [[a-guard-must-be-satisfiable-not-just-failable]] · [[enumerate-the-transforms-between-authoring-and-use]]

The same rule binds a screening pattern handed forward between sessions, which is a deny list wearing a regex's clothes: its HITS look like a measurement, so the count it returns is believed as the population.
Measured 2026-11-23 on the your-web-app packs: an inherited alcohol pattern reported 58 cards and named no drink — no `wine`, `beer`, `ale`, `rum`, `cocktail` or `liqueur` — while a vocabulary derived from the world found 97 cards over 32 glosses, the two largest of them a sangria decoy on 25 cards and "wine mixed with honey" on 19, both invisible to it.
Re-derive the candidate vocabulary and report BOTH counts before screening anything, and group the hits by DISTINCT GLOSS rather than by card: one gloss sat on 28 cards, so a card count and the count of entries that actually have to be rewritten differ by an order of magnitude, and quoting the card count overstates the work.

**Three rounds of bypasses on one rule means invert it (your-extension-project, 2026-11-28).** A refusal over a model's one-sentence reply — written because the page's own content reaches the model and the reply reaches the person — was beaten three times running by an automated reviewer. A list of endings missed `.рф` and an ideographic full stop; a Public Suffix List lookup over every dotted run then missed a trailing hyphen its own hostname validator rejects, a full-width full stop, `tel:`, `//host`, an IPv6 bracket literal, and an address written as one integer. Each round the list got longer and the next shape got through, because a deny list admits every character nobody has thought about.

The repair was to invert it, and the inverted rule is SHORTER than the second deny list. The sentence's own alphabet is tiny, so: allow letters, marks, digits, spaces and a named set of ordinary punctuation, and refuse the four things an address needs that the sentence does not — a dot between two characters that are not both digits, an `@`, a `:` or a slash, and four dotted numbers or seven digits in a row. **Measured against the ten bypass shapes found across the three rounds, the list of endings admitted nine and the allowlist admits none.** An allowlist written over Unicode CATEGORIES has the same hole one level up, so expect a fourth round: `\p{L}` admits the modifier letters where Unicode keeps the colon look-alikes, and even `\p{Lo}` holds dot look-alikes such as U+A78F. Name each category you allow instead of writing `\p{L}`, which refuses `\p{Lm}` by construction, and fold the handful of look-alikes inside the categories you do need. Then STOP and write the stopping reason in the code: the residue after that is VISUAL ONLY — a character that resembles a separator does not make a working address, so what is left is a person retyping what they read, not a link they can follow — and the complete answer, if proportionality is ever rejected, is one Unicode confusables fold plus a decision about which scripts the product supports, never a sixth list. Two lessons sit beside the inversion. The count of rounds is the signal: a second bypass on one rule is a shape problem, not a coverage problem, so stop extending and invert. And an allowlist's first draft will refuse something legitimate — mine refused the curly quotation marks that `NFKC` does not fold to the straight ones, and it still refuses `e.g.` along with the domains — so the keeping direction needs its own rows, and whichever legitimate shapes it costs must be named in the comment as a decided price rather than discovered later as a bug.
