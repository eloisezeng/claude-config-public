---
name: measure-what-reaches-context-not-disk
description: A truncating SessionStart injection silently drops most of the memory index; measure what reaches context, not what is on disk.
metadata:
  type: feedback
scope: global
---

Anything injected at SessionStart is capped, and a cap without a COUNT in its
notice loses data silently. `inject-global-memory.sh` truncated the global memory
index to 12,000 chars and said only "truncated": 69 of 123 memories (56%) reached
no session at all, for months. The memory system looked healthy from the file.

Three separate errors compounded, each invisible alone:

- **Billing the file, not the injection.** MEMORY.md is 8,479 tokens on disk but
  only ~2,900 were injected. A first pass at a budget tool measured the file and
  overstated session cost by 39%, while missing that the rest was being *lost*.
- **Byte/char mixing.** The hook tested `${#out}` (characters) but sliced with
  `head -c` (bytes). 3-byte em-dashes made it cut ~166 chars early — dropping an
  entry the cap allowed, and disagreeing with the Windows runtime, which sliced
  characters. The parity test pinned the budget NUMBER, so it saw nothing.
- **A predicate written against the old format.** After the index was compacted
  to `- slug`, a counter still matching `- [` reported 122 of 123 dropped.

**The fix is not a bigger cap — it is a cap that abbreviates instead of drops.**
Truncating an entry's prose is recoverable; dropping its NAME is not, because an
unlisted memory can never be unfolded and the mistake it exists to prevent just
gets made again. Binary-search the largest per-entry cap that fits and cut only
the entries above it: 125 of 125 memories now reach context at the same 12,000
chars, where 66 did before. Only then is raising the budget a real choice, and a
priced one — 20,000 chars buys 122-char hooks for about +1,800 tokens a session.

**A budget guard must not redden on honest growth.** Enforce PER-ENTRY size
(MAX only) plus the invariant `dropped == 0`; report every total AND every MEAN as
the bill without failing on them. A ratchet on totals fails the moment a genuine
new memory is written, and a guard that fails on correct behaviour gets switched off.

**A mean is a total wearing a per-entry label.** This rule previously said to
enforce "mean and max", the guard was built that way, and it cost a red tree:
measured 2026-09-02, an honest 646 B directive — well inside the 977 B per-entry
limit — pushed the mean 387 -> 389 B and failed `--check`, and holding that mean
would have required every future directive to come in under 372 B, below the
corpus average of 389. Divide by N and a metric stops being something a writer
controls: it moves when someone ELSE writes. Test the classification the same
way — compute what a single new honest entry of typical size does to the metric;
if it rises, the metric belongs in the bill, whatever it is named.

**Read the cap from the ratchet, and check an entry's HEADROOM before folding into it.**
The per-entry limits are down-only and live in `bin/context-budget.json`, so the number is read,
never remembered: measured 2026-11-20 it is 700 B for a working directive and 522 B for a
`MEMORY.md` index line, both well below the 977 B the 2026-09-02 measurement above was taken under.
Folding a new rule into a related directive is the default instinct and the cap is what decides:
that day's target entry was already 656 B, leaving 44 B, so a 356 B clause took it to 1,098 B and
`hooks/context-entry-size-gate.mjs` failed the turn that wrote it. Restoring the entry byte-for-byte
and giving the rule its OWN 529 B entry passed, and `bin/context-budget.py` then read the longest
directive at 700 B of 700 B — the pre-existing maximum, so neither entry moved the ratchet.
A new entry is free; a bloated one is not, which is the whole point of enforcing PER ENTRY.

**Why:** a silent cap converts an accumulating index into an invisible one, and
every guard around it (parity test, sanitizer, suite) can be green throughout.

**How to apply:** measure the artifact that REACHES the consumer, by running the
producer and diffing — never by reimplementing its truncation arithmetic. Make
every cap name the count it discarded, so the loss is a defect report rather than
a formatting note. Assert runtime parity on OUTPUT, not on the shared constant.
Slice and measure in the SAME unit. And re-check any counting predicate after the
format it reads changes — see [[verify-claims-against-artifacts]],
[[a-control-must-match-the-probes-shape]], [[absence-needs-a-probe-that-could-see-presence]].

**The harness is a cap too.** A hook output of 10,000 chars or more is saved to a file
and the model gets a 2,048-byte PREVIEW (measured 2026-11-19 from transcripts: largest
ever inlined 9,971, smallest ever replaced 10,045), so a producer that drops nothing
still loses 88% of a 25 KB index. The global index is therefore split into parts of
≤ 9,000 bytes, one SessionStart hook per part (`inject-global-memory.sh --part=N`,
`parts=` in that file). Verify by reading the session TRANSCRIPT's `hook_success.content`
(what the model received), never the hook's stdout.

**An abbreviating cap can still cut a NAME.** Abbreviating instead of dropping is only half
the rule: the cap also has to know WHERE an entry's prose begins. Measured 2026-11-20: the
global index's abbreviator split each entry at the FIRST ` — `, which for every entry whose
link text is its slug separates the link from the hook — but one live entry carried an em dash
inside its TITLE, so the split put `](slug.md)` inside the hook and the cap trimmed it away.
That memory injected as `- [An inherited prediction names a population` and no session could
Read the body it names, while the entry COUNT stayed right, so every count-based check read
green and only a set comparison could see it. Derive a cap's split point from STRUCTURE (after
the link), never from the first occurrence of a separator character, and assert the property
directly: no injected entry may open `- [` and never close the bracket.
