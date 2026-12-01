---
name: a-registry-pairing-key-must-not-digest-its-whole-subject
description: A guard pairing human adjudications to a derived set must key on the clause the adjudication rests on, chosen by measuring the subject's churn rate, never on a digest of the whole subject
metadata:
  type: feedback
scope: global
---

When a guard DERIVES a set of subjects from the tree and requires each to be either proved by a
classifier or ADJUDICATED in a registry, the pairing key between entry and subject is a design
decision with a measurable recurring cost, and the obvious choices are both wrong.

A LINE NUMBER moves on every edit above it. A DIGEST OF THE WHOLE SUBJECT reddens on every edit
that provably cannot affect what the adjudication claims — and a guard that reddens on changes it
is not about is a guard that gets widened or switched off. Decide it by MEASURING the subject's
churn, not by taste: `git log --since=90.days -p --unified=0 -- <the files>` piped through an awk
that counts commits whose diff touched a line matching the subject's own shape. Measured on one
repo: 30 commits in 90 days changed the text of a SQL aggregate statement in the 33 files holding
them, so a whole-statement digest would have forced about ten re-dispositions a month on pull
requests that changed nothing about scope.

Key instead on an EXCERPT the entry's author picks — the clause the disposition actually rests on —
with a declared minimum length, required to match exactly ONE derived subject of its file. That is
self-documenting (a reviewer reads the clause beside the reason) and self-checking (a rewrite that
invalidates the reason breaks the pairing). It is sound because the CLASSIFIER is the detector and
the registry is only adjudication: loss of scope is caught mechanically on every run, so identity
has to be stable enough to pair, not strong enough to detect.

Assert SIX failure kinds, not one, because a single boolean lets the cheap ones hide behind the
loud one: a subject nobody adjudicated, an entry whose subject has gone, an excerpt matching
several subjects, an entry on a subject the classifier now proves BY ITSELF (dead weight that
otherwise survives forever), a subject adjudicated twice, and an excerpt short enough to pair by
accident. Expect one of these to be UNSATISFIABLE on the first run: a subject that is a strict
SUBSTRING of a sibling of its own file is a shared FRAGMENT interpolated into the subjects that
run, so no excerpt of it can ever match exactly one — label it as enclosed and discharge it through
its enclosers, each proved or adjudicated in its own right, and write the limitation down.

**Why:** the registry is the part a person maintains forever, so its cost per unrelated change is
what decides whether the guard survives; and a pairing rule that cannot be satisfied reads as a
defect in the subject rather than in the rule.

**How to apply:** before writing the registry, measure the churn of the subject's own text and
state the number beside the key you chose; make the pairing a pure function returning every failure
kind separately; mutate the reverse direction (an entry with no subject) and the dead-entry
direction, because a forward-only pairing passes while the allowlist is widened without a subject.

Related: [[a-denylist-only-holds-what-someone-typed]], [[a-new-detectors-first-run-measures-the-detector]],
[[a-guard-must-be-satisfiable-not-just-failable]], [[a-ratchet-lands-into-a-tree-that-kept-growing]]
