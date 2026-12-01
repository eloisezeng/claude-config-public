---
name: a-string-search-over-rendered-markup-fails-in-both-directions
description: An assertion that searches rendered markup as a string misses the attribute spellings a browser honours AND fires on ordinary text that merely looks like an attribute, and the false positive is the costlier half because it accuses a subject that claims nothing
metadata:
  type: feedback
scope: global
---

An assertion about rendered markup — "this card claims no link role", "no element is hidden", "nothing carries a destination" — is a claim about the DOM the browser builds, while a string search is a claim about the bytes.
Those two differ in BOTH directions at once, and a single-spelling check such as `drawn.includes('role="link"')` hides both halves.

The false NEGATIVE is the one you expect: an attribute has many spellings a browser honours.
Quoting is optional, attribute names and many values fold case, whitespace is allowed around the equals sign, and a value that is a TOKEN LIST resolves to its first recognised token — so `role="link button"` gives the element the link role while a check demanding `link` be the whole value walks past it.
Enumerate the spellings and count them: my eleven-case probe was missing a twelfth that a counter-party review found.

The false POSITIVE is the half that costs more, and it is easy to miss because the test is green.
A string search scans the entire rendered artifact, including TEXT nodes, so content that merely looks like an attribute satisfies it: an author name of `A role=link`, escaped into ordinary text, failed the assertion although no element claimed anything.
That is a loud red at the WRONG SUBJECT — the next reader debugs the renderer, which did nothing — and it is the same shape as `[[a-missing-check-may-fail-loudly-at-the-wrong-subject]]`.

Read the structure instead, and the fix is small.
Match opening tags, pull the attribute out of each tag, and split its value into tokens.
Scoping to tags is SOUND exactly when the template escapes `<` and `>` in every interpolated value, because then no attribute value or text node carries a raw `>` and `[^>]*>` ends at the tag's real close — so verify that escaping before relying on it, rather than assuming it.

State the rule's BOUND in the code rather than leaving it implicit, and prefer the strict direction.
Reporting a `link` token in ANY position is stricter than ARIA's first-recognised-token rule, so `role="button link"` is a button to a browser and is still reported; that is correct when the subject must claim that role in no position at all, and it spares every caller the ARIA vocabulary.
An overclaiming comment is its own defect: "every spelling a browser accepts" was false when I wrote it.

Prove both directions with mutants, because one direction proves nothing.
Arm the spelling the old check missed and require a kill; arm a text node that merely looks like an attribute and require SILENCE, then restore the old assertion and watch it redden on that same input.
Ship the rule as a pure function with its own rows — half of them asserting silence — since a rule tested only through one rendered fixture is tested at one point.
This is `[[a-guard-that-re-reads-source-as-code-is-lexing]]` applied to OUTPUT rather than source: there the remedy is the compiler's parser, here it is reading the tag and its token list.
