---
name: a-listing-label-is-not-a-job-id
description: The six-character [ref] that ListAgents prints beside a session is a display label that nothing on disk records, so a lane saying "Seat `name [79efd8]`, busy" can never be checked again; name a seat by its 8-character job id from ~/.claude/jobs/, and record ownership as a check to run at dispatch time rather than as a fact
metadata:
  type: feedback
  scope: global
---

The bracketed id `ListAgents` prints beside each session (`[79efd8]`) is a display label.
No job directory, dispatch record or transcript carries it, so once the listing moves on nobody can resolve it to a seat, attach it, or tell whether it is still busy.
A seat's durable identity is its job id, the 8-character directory name under `~/.claude/jobs/` (or `~/.claude1/jobs/`).

**Why:** measured 2026-11-30, one open lane held back a decided build with three lines of the form "Seat `name [hex]`, busy".
All three ids matched no job in either config root, and the three seats they meant had all finished within hours, so the lane told every later session the work was owned when nobody was on it.
That direction of error is the costly one: a false "owned" makes the next session skip the work, while a false "unowned" surfaces in front of a person.
Ownership of the same files then moved twice more while it was being re-measured, so even a correct job id would have gone stale.

**How to apply:**
- In a lane, handoff or brief, name a seat by its job id, never by the listing's label.
- Do not record "file X belongs to seat Y" as a standing fact; record the files the work touches and the check to run at dispatch time (open pull requests editing them, live jobs in `~/.claude/jobs/`).
- When a lane's only reason to hold work is "seat Y is busy", re-measure Y before trusting it.
- `inject-ops-lanes.sh` flags `SEAT ID MATCHES NO JOB` at session start for any open lane whose seat line carries a bracketed id no job directory starts with, unless the same line names a job id that resolves.

Related: [[a-sessions-listed-name-may-be-its-truncated-objective]], [[a-live-lane-is-the-one-the-listing-cannot-show]].
