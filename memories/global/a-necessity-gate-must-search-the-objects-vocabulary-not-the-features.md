---
name: a-necessity-gate-must-search-the-objects-vocabulary-not-the-features
description: A necessity gate's synonym list must name the DOMAIN OBJECT the machinery holds, not only the feature being built, because existing code is named for what it stores and the new feature for what it does
metadata:
  type: feedback
scope: global
---

A necessity gate searching the FEATURE's vocabulary misses machinery named for the OBJECT it holds.
Existing code is named for what it stores; a new feature is named for what it does, and the two
vocabularies rarely share a word.

Measured 2026-11-21, your-project analyzer. The feature was "automatic saving of every analysis plus a
replay test that stops a merge when a result moves". The first search —
`git grep -il 'saved.song\|savedsong\|save_analysis\|replay\|baseline' -- '*.py'` — returned ten
hits and **not one was relevant**: an in-flight bound, two repair fixtures, a scale test, four
retired caption notes. It read as a clean "nothing exists". The second search, over the
DOMAIN OBJECT instead — `git grep -il 'capture.*record\|recording.*manifest\|capture_dir'` —
surfaced `analyzer/tests/capture_manifest.py` and `tests/test_capture_manifest.py`, which already
replay seven real captures through the production decode and hold each to a recorded verdict:
roughly 70% of the thing about to be built, including the decode path, the digest pin, the
UNAVAILABLE-by-name discipline and the shared audio-root derivation.

So write the synonym list in two halves before searching, and paste both commands with their hits:

1. What the change DOES — the verbs and the feature's own name.
2. What it HOLDS — every noun for the artifact, the record, the directory, the manifest, the
   fixture, the digest. This is the half that finds things, and it is the half that gets skipped.

Then classify every hit reuse / extend / superseded, and expect the blocker that forbids reuse to
be **lifecycle** rather than shape. Here the shapes matched almost exactly and the gate still came
out "extend, do not reuse": that manifest is a tracked tuple of literals a person measured by hand,
and the requirement was a record the running program writes by itself carrying 1-25 MB of bytes
that must never enter the repository. Name which store is which in the spec, or the next stage
re-decides it.

Related: [[necessity-gate-searches-the-whole-repo]] is the SCOPE rule (search every round, stream
and worktree from the repo root) and this is the VOCABULARY rule; a gate can satisfy one and fail
the other, which is what happened here — the scope was the whole repo and the word list was wrong.
See also [[a-progress-filter-matches-the-subjects-own-vocabulary]] for the same vocabulary mistake
pointed the other way.
