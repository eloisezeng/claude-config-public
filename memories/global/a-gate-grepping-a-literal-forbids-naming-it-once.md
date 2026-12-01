---
name: a-gate-grepping-a-literal-forbids-naming-it-once
description: A completion gate that greps a directory for a literal is unsatisfiable once the correct design names that literal once elsewhere, so the gate demands the defect it was written to prove absent
metadata:
  type: feedback
scope: global
---

A done-check, runbook gate or lane ledger check written as "the consumer's directory contains the
string X" is a PROXY for "the consumer reads X". The two come apart the moment the right design
names X ONCE — in a shared contract, checked against the generated source of truth — and has the
consumer import the symbol. The literal is then absent from the consumer's directory BY
CONSTRUCTION, the gate refuses, and the only way to satisfy it as written is to inline the literal
back: exactly the fail-open the constant exists to prevent, because a string-typed code compares
clean, type-checks and goes unreachable on a rename.

Do not reach for the override and do not weaken the gate. REPAIR it in the same change, strictly
stronger, testing the chain rather than one string in one place: grep the consumer for the SYMBOL
and the contract for the symbol's BINDING to the literal. Run both legs before writing them down,
record why the original was unsatisfiable, and say which side moved.

Measured: `git grep -F 'format.unknown' -- extension/src` found nothing after the one spelling
moved to `export const FORMAT_UNKNOWN = branchedOn("format.unknown")` in the shared wire contract,
where `branchedOn` throws if the corpus has dropped the code. Two legs replaced it and both pass.

This is the sibling of `[[a-done-check-may-not-grep-a-symbol-that-does-not-exist-yet]]`: there the
gate named an identifier nobody had chosen, here the identifier exists and the gate names the wrong
PATH for it. Both are the same class — a gate written against a text location rather than a
property — `[[a-mention-is-not-a-property]]`,
`[[a-declared-gate-command-may-never-have-been-run]]`.

THE SECOND SHAPE, the mirror image: a gate asserting a literal is GONE forbids the comment that
records the removal. A retirement's right design writes down what went and why, in the file that
lost it, so the literal survives in prose exactly where the gate greps. Measured 2026-11-30: a
done-check's `plan-route-gone` and `handleplan-gone` clauses read `server/src/agent.ts`'s two
history comments — `POST /v1/plan` at line 4, `handlePlan` at line 176 — as the route still being
live, and would have refused a correct tree after the merge. The repair pairs an ARTIFACT-level
clause (the path is absent from the wire's declaration file AND the generated constants both
sides read, so it cannot be called whatever a comment says) with a source clause that drops lines
opening with `//`, `*`, `/*` or `#` and PRINTS what survives. Control a comment filter BOTH ways
or it is a blanket pass: at the pre-change ref the same predicate must still find the real
`export async function handlePlan(`, the `import`, and the route-table entry.

The NEGATIVE direction fails the same way and is easier to miss. A gate for a REMOVAL, written as
"the literal X is absent from this file", is unsatisfiable the moment the removal explains itself —
and recording why something was deleted, where it used to be declared, is the correct design, not a
lapse. Grep the DECLARATION's syntax instead: `X(` for a method, `export const X` for a value, so
the clause reads "the thing is gone" rather than "the word is unsaid". Then run both sides: the
negative before the landing and the positive after it.

Measured 2026-11-30: a done-check clause `! git show origin/main:extension/src/store/store.ts |
grep -q 'discardCorrupt'` would have refused the lane close for ever, because the commit that
removed the method left a fourteen-line comment naming it once where it had been declared. Changing
the needle to `discardCorrupt(` left the clause exact: exit 1 before the merge, exit 0 after it.
