---
name: a-documents-stale-count-is-named-by-the-commit-that-built-it
description: When a plan, spec or comment names N of something and the code carries fewer, the commit that BUILT the thing spells out all N in its own words; `git log -- <file>` answers what the current code cannot, because the code shows only the survivors.
metadata:
  type: feedback
scope: global
---

A document that names a COUNT or a PAIR — "the panel's own two notices", "the three callers", "both halves" — is a claim about the moment it was written.
When the code now carries fewer, reading the code cannot settle what the missing one was, because the code shows you only the survivors.
Reasoning over it produces a HYPOTHESIS that is plausible, unfalsifiable from the same source, and usually wrong.

**Go to the version-control record instead.** `git log -- <the file the phrase is about>` names the commit that built the thing, and such a commit's TITLE and body routinely spell out every member by name and by requirement id.
Measured: "carry forward the panel's own two notices" had one drawable notice in the code and a predecessor's window spent its runway on a hypothesis that named the wrong subsystem entirely.
`git log -- extension/src/panel/main.ts` returned `1542f72` titled "Build the two panel notices: the page-access line and the lost-request sentence", whose body named R-286 and R-287.
One command replaced the whole hypothesis, and the hypothesis was falsified rather than merely unconfirmed.

**The fact then names the direction, and the fate line decides it.** With both members named, look up each one's own disposition in the authority document — here each requirement's `Version 2 fate:` line, which read `retained with changes` for one and `retired` for the other.
The document was the losing side: its count was stale because version 2 had reduced the pair to one, and the code was right.
That is the direction a code-versus-document mismatch usually does not take, so state it with the evidence rather than asserting it, and fix the document in the SAME commit — see [[codex-parallel-lenses-beat-serial-rounds]] on re-measuring the code before conforming to a doc, and [[a-codebase-may-have-rejected-your-fix-in-writing]] for the sibling case where the decision lives in prose the typecheck cannot see.
