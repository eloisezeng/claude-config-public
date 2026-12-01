---
name: a-must-run-last-step-is-broken-by-its-caller
description: A generator whose header says it must run LAST states an invariant only its CALLERS can keep, so audit the callers rather than the step, and seal at the chokepoint that decides what ships.
scope: global
metadata:
  type: reference
---

A step that seals an identity over other steps' outputs — a release manifest, a lockfile, a
checksum, a bundle digest, an index — can only be correct if nothing writes after it. Its own file
usually SAYS so, and that comment is both correct and powerless: the invariant lives in every
CALLER, and a pipeline can break it from outside while the step and its tests stay green. So when a
digest is stale, do not read the generator; enumerate the callers and ask which of them writes a
covered file after calling it.

Expect MORE THAN ONE writer, and expect one of them to be a REVERT rather than a write. Measured in
`your-university_scheduler`, 2026-12-01: `scripts/gen_site.mjs` seals `public/release.json` last, exactly as
its header demands, and the nightly workflow then ran `refresh_calendar.py`, rewriting two published
files afterwards — plus the staging step's own `git checkout --` of those same two files, in the
other direction, which the lane's candidate list had not named at all.

Settle it by restoring ONE candidate's bytes and recomputing: the committed manifest said
`4bf46b505c8a9dad` while the committed tree hashed to `c45e5e7a9c875124`, and restoring only the two
calendar files to their parent content reproduced `4bf46b505c8a9dad` byte-exactly. That names the
writer rather than suspecting it.

Fix it by sealing at the CHOKEPOINT — inside the step that decides what is published, after the last
writer and before the stage/commit/upload — never by reordering two steps, because the write and the
seal are two effects that must happen together and a separate step is one a future writer gets added
after. Add a `--check` re-read immediately before the irreversible act so a writer inserted later
reddens that run rather than the next innocent change. Pin ORDER, not mention: a seal written before
the revert is the whole defect with the name present, so assert positions and arm a mutant that only
MOVES the call. Guard the order assertions against vacuity too — `a !== -1 && a < b` passes when `a`
is absent, since `-1 < b`.

Finally, ask what judges the pipeline's own output. A push made with a CI token starts no workflow,
so the refresh's commit was never tested and the red surfaced on the next unrelated pull request,
where it read as that change's fault — and it then sat behind an earlier failing step for three runs.
See [[a-jobs-first-failing-step-hides-the-steps-behind-it]] and
