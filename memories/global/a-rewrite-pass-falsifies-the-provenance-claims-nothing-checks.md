---
name: a-rewrite-pass-falsifies-the-provenance-claims-nothing-checks
description: A tone or copy-edit pass rewrites quoted sentences while the note claiming they are verbatim survives untouched, and no structural or numeric validator can see it
metadata:
  type: feedback
scope: global
---

A rewrite pass handed somebody else's prose — a tone pass, a copy edit, a plain-language
pass — will reword a sentence that some OTHER sentence claims is a quotation. The claim
and the quotation are different strings in different places, so the rewriter moves one and
leaves the other, and the artifact now asserts "this is the definition from `CONTEXT.md`,
word for word" above a sentence that is not. Measured: a Codex tone pass over ten slides
rewrote the deck's opening line from the repository's own glossary definition while the
speaker note under it still said "word for word".

**Every mechanical check I ran was blind to this.** A structural validator comparing the
tag-and-attribute skeleton passed all ten slides, because rewording text changes no tags. A
multiset comparison of every number on every slide found zero changes, because the rewrite
touched no digits. Both checks are worth running and neither can see a broken provenance
claim, because the defect is a relationship between two sentences, not a property of either.

So before accepting any rewrite, grep the artifact for the vocabulary of provenance — "word
for word", "verbatim", "its own words", "quoted", "exactly as", a quotation mark around a
sentence — and for each hit RE-READ the cited source and compare byte-for-byte. Restore the
source's wording rather than softening the claim: the claim is why the sentence is there.
The same move applies to any claim the rewrite cannot see itself breaking — a count in one
sentence describing a list in another, a "three reasons" above what is now four.

Read the prose diff too, sentence by sentence, even after the mechanical checks pass. The
second defect in that same run was a heading weakened from "The same machinery RUNS on a
video page" to "has a place on a video page", trading an accurate claim for a vague one.
No validator can score that; only reading can. Keep everything else the pass changed —
`[[verify-claims-against-artifacts]]`, `[[a-mention-is-not-a-property]]`.
