---
name: a-mutants-killer-is-decided-by-which-input-difference-the-assertion-rests-on
description: A mutant is only observable through an assertion whose two compared runs differ in the input the mutant reads, so an integration row whose answer comes from an EMPTY branch cannot kill a mutant on the non-empty branch, and an equality property over two calls of ONE implementation cannot kill any mutant that moves both of its sides.
metadata:
  type: feedback
scope: global
---

Name, for every mutant, the two runs the killing assertion compares, and ask whether the mutant's
edited line is reached differently in them. Where it is not, the mutant is unobservable through
that assertion no matter how strong the assertion looks, and the plan's mutant table is wrong about
the killer rather than the test being weak.

Two shapes produce this, and both were measured in one arc:

**An integration row whose answer comes from an EMPTY result cannot reach a mutant on the non-empty
branch.** A coverage check was changed to measure a grid's tail against where a beat model still
finds a pulse, and the headline recording became accepted. The plan named that recording's
end-to-end row as the killer for the mutant that reverts the measured end to the old reference. The
mutant SURVIVED, because for that recording the probe places NO beat past the grid's last beat: the
answer returns at the empty branch, and the edited line is never executed. What the fix establishes
about that subject is a NEGATIVE — there is no pulse after the song — which is also the more honest
description to write down. The real killer was the pure decision table, four of whose rows put a
value on the non-empty branch.

**An equality property over two calls of the same implementation is vacuous for every mutant that
moves both sides alike.** Faced with a comparison mutant (`>` relaxed to `>=`) that survived a
twelve-row table, the tempting repair is a property saying "adding a boundary value changes
nothing". It can only fail for a mutant whose effect DEPENDS on the difference between the two
inputs, and that was the one mutant provably unobservable; a control mutant removing a clamp — a
real defect the table kills in one row — survived the property. A check that cannot fail is an
absent check wearing a test's name.

So prove the comparison unobservable instead, as arithmetic over the whole input space (admitting a
value equal to `x` cannot move a maximum already taken against `x`), record that proof as a comment
at the line where the next reader meets the operator, and do not ship the ceremony. See
`[[a-surviving-mutant-may-mean-the-property-is-unobservable]]`,
`[[a-mutant-must-arm-where-the-consumer-reads]]` and
`[[wall-clock-ceilings-measure-the-machine]]` for the sibling cases.
