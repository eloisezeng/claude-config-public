# Encode constraints as guards, then in the shape

> Part of the `codex-converge` skill: `~/dotfiles/claude/skills/codex-converge/SKILL.md` says which stage reads this file.
> Every script path below (`$SKILL/run-codex.sh`, `loop.py`, `mutate.py`, `profile-loop.sh`, `review-output.schema.json`) is relative to the skill directory `~/dotfiles/claude/skills/codex-converge`, not to this `references/` folder.
> A section named in the text ("Keeping the loop short", "Who implements", "Encode constraints as guards", "the gate above/below", "the preflight above") is located by the section index in SKILL.md; "above" and "below" mean the order of that index.

## Encode constraints as guards, not prose

A constraint written as a sentence can be contradicted silently by the next plan; a constraint
written as a test fails the build. Whenever an architectural decision is mechanically checkable,
the plan gets a guard task and the decision moves into it.

Checkable, in practice, is broader than it first looks:
- **A closed set of privileged call sites** — which modules may reach a money call, a raw credential,
  a destructive statement. Enumerate them in an exported constant, assert the set in a test, and
  require each entry to carry its justification beside it.
- **A boundary that must not be crossed** — a token, an import, a column that certain files may not
  read. A source scan with an allowlist, each entry commented with WHY it is permitted.
- **A default that must stay safe** — assert the seeded value, not just the resolver.
- **A shape that must not grow** — the exact element sequence of a surface, so an unreviewed
  addition fails rather than blends in.

The test's failure message is the design document: it should tell whoever tripped it what the
constraint is and where the decision was recorded, so the next person either complies or changes the
constraint deliberately. **Adding your file to an allowlist must be a conscious edit with a reason —
that friction is the entire mechanism.**

Prefer a guard at a CHOKE POINT over flags each call site must remember: the flag shape is
fail-open, and the next component written the obvious way silently reinherits the bug.

### …then encode the guard in the SHAPE, which is one step further

Prose → guard is where this section used to stop, and stopping there has a measured cost. Over four
weeks of one arc, 28 fix commits titled "harden / enforce / validate … invariants" added **~110
`throw` statements against ~27 type-or-schema constructs**, ending at **316 throws in 8,725 lines —
one every 28 lines**, with 15 of the 28 landing in the same 2,893-line module. Every round was
correct and converged; the invariants still ended up as scattered interior checks.

A finding of the form "X can be invalid *here*" is a **type** bug. The check closes the finding;
only the shape closes the class.

- **Parse at the boundary, don't validate in the interior.** One function turns untrusted input into
  a narrowed type — a discriminated union, a branded id, a non-empty array, a required
  non-optional field — and every downstream signature takes that type. A `throw` at depth 3 says the
  type at depth 0 was too wide.
- **Prefer impossible to loud.** A required parameter fails in CI at every call site at once; a
  runtime assert fails on one production path, later, in front of the user.
- **Two effects that must happen together are one function, one transaction, and the second's data
  is a required never-defaulted parameter of it.** Left to call-site discipline the pair holds until
  the first resume/backfill/retry path, then fails silently and writes no artifact to point at.
  (Measured: 735,506 names committed with no downstream wake, 734,892 archived unscreened.)
- **Anything that REPORTS what a run did queries the rows by run id**, rather than counting what the
  run returned — the return path and the write path diverge the moment anything writes mid-run.
  (Measured: a run that spent \$0.119 and filed an approval card logged itself a no-op.)
- A guard is genuinely right where the constraint is **dynamic** — a live budget, a clock, a vendor
  response. It is wrong wherever the caller could simply have been unable to say the invalid thing.
