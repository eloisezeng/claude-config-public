---
name: a-clause-is-unkillable-while-a-sibling-clause-rejects-the-same-input
description: A mutant removing one clause of a multi-clause predicate SURVIVES whenever every control carries a second disqualifier a sibling clause rejects independently, so the control that arms clause N must have clause N as its ONLY disqualifier, and a clause no mutant can kill is dead code wearing a rule's clothes.
metadata:
  type: feedback
scope: global
---

Write one control per clause whose ONLY disqualifier is that clause. A predicate of several
clauses looks covered when a control exists per clause, but each control is usually a realistic
input that several clauses reject at once, and the FIRST one to fire is the only one the control
measures. Remove any later clause and the verdict does not move, so its mutant SURVIVES — and that
survival is a claim about the predicate, not about the test.

Read such a survival as one of two findings, and settle which before touching a test:

- **The clause is REDUNDANT, which is a defect in the code.** A clause no input can reach is dead
  code wearing a rule's clothes: it reads as a guarantee and provides none, and the next editor
  deletes it or rewrites around it with no test to notice. Repair the shape so the clause becomes
  the sole arbiter of the input it is about, rather than adding a test for a branch nothing reaches.
- **The CONTROL is wrong**, carrying an incidental second disqualifier. Construct the minimal input
  that only this clause rejects. It is usually a shape the tree does not yet contain, so name it in
  the comment as hypothetical and name the real spelling it would arrive as.

Measured 2026-11-26 on a three-clause predicate separating a shape SPECIFICATION from the
construction of a stored row. Clause 3 killed at once. Clause 1 (no shorthand key) and clause 2's
literal set both SURVIVED, and both survivals were code defects: clause 1 was unreachable because a
shorthand member was given an EMPTY value span, which failed clauses 2 and 3 on its own — the span
now holds the key identifier, which is what a shorthand's value IS — and clause 2's literal set is
consulted only INSIDE a call's arguments, which no control had exercised. After the repair clause 1
still survived, because every existing control carried a data literal clause 2 rejected
independently; the control whose only disqualifier is the shorthand finally armed it. Three
clauses, three kills, in both importing guards, each with the control green inside the mutation
copy first.

Related: [[a-mutants-killer-is-decided-by-which-input-difference-the-assertion-rests-on]] names the
sibling shape, where the assertion's two runs do not differ in the input the mutant reads;
[[a-surviving-mutant-may-mean-the-property-is-unobservable]] names the third.
