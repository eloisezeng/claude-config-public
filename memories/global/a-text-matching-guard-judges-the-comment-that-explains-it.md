---
name: a-text-matching-guard-judges-the-comment-that-explains-it
description: A guard matching a call site in raw source takes the FIRST hit in the file, so a comment explaining the rule is judged AS the rule and the correct file is refused; ask the tokenizer the file already imports, extract the decision so the class can be pinned, and prove the widening moved nothing
metadata:
  type: feedback
scope: global
---

A guard that finds a call site by matching RAW SOURCE takes the first hit anywhere in the file, and prose is source.
Write a comment explaining the rule and the comment becomes the thing judged, so the guard REFUSES a file that is correct — the opposite polarity from the false pass in `[[a-mention-is-not-a-property]]`, and the reason it is hard to see: the file under suspicion is the one that obeys.

Measured 2026-11-29 in `your-university_scheduler`: `agents/check_clock_pinned.mjs` matched `/clock\.setFixedTime\(([\s\S]*?)\);/` and refused `agents/test_account_page.mjs` with "pins the clock to a computed value (NOW)".
That file pins its clock correctly at line 431.
A comment I added at line 70, explaining that the clock IS pinned, contained the call form, and the lazy `[\s\S]*?` ran from the comment's `(` to the next `);` three lines below, so the reported "value" was a fragment of my own prose and the message spilled across lines.
That spill is the tell: a verdict quoting English is a verdict about a comment.

**Why:** the remedy was already written down INSIDE the guard, where nobody debugging the symptom looks.
The same file's sibling question — "does this file drive a browser?" — had been moved off the raw text to the project's tokenizer, and its header says why, naming the file it used to refuse for QUOTING a call in a string.
One question in the file got the fix and the other kept the defect, so the lesson existed, was correct, and did not transfer.
Before proposing anything, read the guard's own header for the decision its sibling already took: `[[a-codebase-may-have-rejected-your-fix-in-writing]]` is the same shape one level out.

**How to apply:** ask the CODE.
Use the tokenizer or parser the file already imports rather than adding a comment stripper — here `tokenize`, `isP`, `isId` and `matchParen` were three imports away, the call was found as `. setFixedTime (` in token positions, and the argument was sliced from `src` by the tokens' own indices.
Match the PROPERTY, not the object it is spelled on: requiring the receiver to be literally named `clock` is what lets a file hold the clock in a local and evade the guard, so take any `.setFixedTime(` and say so in a comment.

Extract the per-file decision into a pure function over `(src)` before you try to pin the class, because the guard reads files from its own directory and a planted source is not a file there.
`clockPin(src)` returning `unpinned` / `computed` / `pinned` made six fooling sources judgeable in the house style, and the HALF-BROKEN control is the one that matters: the real call made computed, with and without a comment quoting the correct shape, must still be refused — without it, "ignore the comment" passes equally for "ignore the call", which is a guard that refuses nothing.

Prove a widening moved NOTHING before shipping it, on copies and never in the tree.
Run the old guard and the new one over the real population and require the per-file verdicts to be EQUAL: 107 files, identical, which is the only evidence that changing the mechanism did not change the answer.
Scope that comparison to the per-file lines, since the new guard also prints its own self-test rows and including them makes the sets differ for a reason that is about no file at all.

Related: `[[a-guard-that-re-reads-source-as-code-is-lexing]]` is the general mechanism verdict, and `[[a-guards-mutation-anchor-is-source-text-your-change-can-delete]]` is the same text-versus-code confusion met from the mutation side.
