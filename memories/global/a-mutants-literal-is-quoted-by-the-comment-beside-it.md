---
name: a-mutants-literal-is-quoted-by-the-comment-beside-it
description: a mutation harness requiring its old-literal to match exactly once is defeated by the comment that explains the code, because a well-commented file quotes the very fragment you picked; carry the whole statement, and read a truncated verdict line as the reporter's defect and not the mutant's
metadata:
  type: feedback
  scope: global
---

A harness that refuses an old-literal matching other than exactly once is working when it refuses, and the thing that makes it refuse is usually the comment two lines above the code.
A file written to explain itself QUOTES its own fragments: `credentials: 'same-origin'` appeared once in the statement and once in the sentence saying why, so the harness read two matches and armed nothing.
Pick the WHOLE statement as the literal — `const init = { method, credentials: 'same-origin', headers: { ...headers } };` — rather than the interesting fragment inside it, because the statement is the thing the file says once and the fragment is the thing it discusses.

**Why:** the fragment is what you are thinking about, so it is what you type; a prose-heavy codebase is exactly the one where that fails, and the better the comments the more often it fails.

**How to apply:** before arming, count the literal in the file (`grep -c` / `str.count`) and extend it leftward to the start of its statement until the count is 1; never widen by deleting the comment.
Read a MISARMED as cheap and a truncated `VERDICT` line as expensive: a verdict printed after the failing assertions is lost to any `head -N` that the failures fill, so filter the harness's output on the verdict markers rather than taking a window of it — `[[a-tail-window-is-not-a-failure-report]]`.
Related: `[[a-substring-rewrite-can-redirect-a-mutant-to-the-original]]` and `[[a-mutants-rewrite-rule-can-prefix-match-its-own-subject]]`, which are the two other ways a literal names something other than what you meant.
