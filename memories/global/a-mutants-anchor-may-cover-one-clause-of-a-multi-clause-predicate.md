---
name: a-mutants-anchor-may-cover-one-clause-of-a-multi-clause-predicate
description: A mutant anchored on one LINE of a multi-line boolean leaves the other clauses live, so SURVIVED names the mutant's width and not the test's weakness — one mutant per clause, and read the surviving assertion's subject
metadata:
  type: feedback
  scope: global
---

A predicate written as a multi-line boolean is several RULES, and a mutant whose anchor is one of
its lines disables only the clauses on that line.
The other arms keep answering, the fixtures they cover keep passing, and the battery prints
SURVIVED beside assertions that were never at risk — which reads exactly like a weak test.

**Why:** an anchor is chosen by eye from the source, and a line break inside an expression is
invisible to a substring replace: rewriting
`const OK = (t, i) => isId(t[i-1], "from") || isId(t[i-1], "import")` to `=> false` leaves the
next line's `|| (isP(t[i-1], "(") && …)` attached, so the mutant is one arm narrower than its
label and the two assertions covering that arm survive. The anchor matched, the copy differs from
the original, and every mechanical misarming check — `includes(from)`, `copy !== original` —
passes. The tell is in WHICH assertions survived: all of them belonging to one clause, with the
rest killed. One mutant per clause is also the stronger battery, because each one then names the
clause it retired. See `[[a-substring-rewrite-can-redirect-a-mutant-to-the-original]]` and
`[[a-mutants-rewrite-rule-can-prefix-match-its-own-subject]]` for the sibling failures of the same
replace, and `[[a-clause-is-unkillable-while-a-sibling-clause-rejects-the-same-input]]` for the
case where the clauses genuinely overlap on the input rather than on the rewrite.

**How to apply:** count the predicate's clauses BEFORE arming anything and write one
partially-broken mutant per clause, each naming the assertions it must turn FAIL. When one
survives, group the survivors by clause before calling the test weak — survivors that are all one
clause's are a claim about the mutant. Never reach for a fully-broken mutant to "cover them all":
it fails every arm at once and proves nothing about any of them. Measured 2026-11-26 on
`agents/check_browser_harness.mjs`: one mutant labelled "the import-specifier arm dropped" killed
1 assertion and left 2 SURVIVED; split into one mutant per arm, 12 of 12 assertions were killed.
