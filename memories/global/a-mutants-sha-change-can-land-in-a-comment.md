---
name: a-mutants-sha-change-can-land-in-a-comment
description: A mutation battery's sha256 arming check passes when the pattern matched a comment, so the mutant SURVIVES with the code untouched
metadata:
  type: feedback
scope: global
---

A battery that proves a mutant ARMED by comparing the target's sha256 before and after is fail-open: the file moving is NECESSARY and not SUFFICIENT.
A pattern that matches prose inside a comment moves the hash while leaving the code the parser reads untouched, and the run then reports `SURVIVED`, which is byte-identical to a genuinely weak test.
Require at least one CHANGED LINE that is not a comment (`diff old new | grep '^> ' | grep -vcE '^[[:space:]]*(//|\*|/\*)'`), in the same helper that does the arming.

**Why:** the costly shape is that `SURVIVED` reads as a finding about the TEST, so the next hour goes into strengthening assertions that were already correct.
Measured 2026-11-29: a mutant aimed at `matchesReqByDept(code, cap)` was written as `s|(\|\| matchesReqByDept\(code, )cap(...)|...|`, where `|` is also the substitution's own delimiter — so `\|\|` became an EMPTY ALTERNATION, group 1 matched the empty string, and the first bare `cap` in the file was rewritten inside a comment on line 721.
The file's hash moved, the arming check passed, and the mutant survived both checks.
Re-aimed with `s{...}{...}`, it was killed by 19 assertions.

**How to apply:** never use `|` as a substitution delimiter in a pattern containing `\|\|` — prefer `s{...}{...}`, which cannot collide with alternation.
Add the non-comment-line assertion to every battery's arming helper, not just the one that caught you, and print the changed lines when a mutant is reported MISARMED so the next reader sees where the pattern landed.
Related: [[a-mutant-must-arm-where-the-consumer-reads]] (the same fail-open one level up, where the consumer loads a generated copy), [[a-mutants-anchor-may-cover-one-clause-of-a-multi-clause-predicate]], [[a-substring-rewrite-can-redirect-a-mutant-to-the-original]].
