---
name: a-lanes-literal-claim-can-outlive-the-harm-it-names
description: An inherited note's literal defect claim can stay true after the harm was cured by a different mechanism, so re-measure the HARM, and expect the real residue to be that nothing guards the cure
metadata:
  type: feedback
scope: global
---

An inherited lane, brief or TODO names a defect AND prescribes a remedy, and those are two claims
that rot at different rates. Re-grepping the LITERAL claim confirms the note and sends you to build
the remedy; the harm may already be cured, by a mechanism the note does not mention, and the
remedy then defends a resource nothing threatens any more.

Measured 2026-11-24, your-project item 9. The note said `scripts/git-hooks/pre-push` runs the full check
on one fixed shared Postgres database with no lock, and asked for a lock plus a private database.
`grep -nE 'flock|lock|CI_LOCAL_DB' scripts/git-hooks/pre-push` still returned nothing, so the
literal claim was TRUE and the remedy looked obvious. The harm — two pushes refused by failures
with nothing to do with the diff, 17 of 5,888 red, all in one file — was gone: a helper landed the
same day the note was written gives every suite that reaches the database a schema named after its
own process. Two concurrent processes of the suite against one shared database: 97 passed in each,
exit 0 in each; with the schema name made fixed, both red and 90 of the 97 tests never ran.

**Re-measure the harm, not the claim.** Reproduce the FAILURE the note describes before accepting
the remedy it prescribes, and read the code the failing file leans on (its support/fixture layer),
because that is where a cure lands without touching the file the note names.

**Then check whether the prescribed remedy could ever have worked.** Here it could not: the
interferer the note itself identified was a sibling's own run, which takes no lock, and a lock only
makes parties that both take it wait. Isolation that needs no cooperation from the other party beats
a lock whenever the other party is not yours to change. Record the refutation in the note, in its
own words, rather than silently not building it.

**Expect the real residue to be that nothing GUARDS the cure.** A cure spread over N call sites with
no guard is one forgotten call site from being undone, and it comes back as a failure that fires only
when a sibling happens to be running and that accuses the branch. Before that helper existed, its
four call sites carried three spellings of one trick and one used a FIXED name. So the deliverable
was the guard: both sets DERIVED from version control and asserted equal, failing closed on an empty
derivation, the per-file check STRUCTURAL through the parser rather than a mention — a file that
calls the helper and never reads its scoped value has isolated nothing, and the mutant proving that
passes the set-equality row — plus the cure's one load-bearing constant pinned.

Related: [[an-inherited-environment-fact-is-a-stale-measurement]],
[[a-prohibition-can-outlive-the-mechanism-that-justified-it]], [[a-mention-is-not-a-property]],
[[verify-claims-against-artifacts]].
