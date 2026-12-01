---
name: a-rerun-creates-a-new-job-id-so-a-recorded-id-names-the-old-sample
description: Re-running a failed GitHub Actions job creates a NEW job id under a new run_attempt, so a job id written down when the re-run was REQUESTED names the attempt that already failed — resolve the id from the run's current attempt, never from the brief
metadata:
  type: feedback
  scope: global
---

GitHub Actions does not reuse a job id on a re-run. `POST .../jobs/<id>/rerun` (or `run rerun --failed`) bumps the RUN's `run_attempt` and mints a **fresh job id** for every job it re-runs. The old id keeps pointing at the attempt that failed, for ever, and `GET .../actions/jobs/<old-id>` answers `conclusion: failure` cheerfully with no hint that a newer attempt exists — `run_attempt: 1` is the only tell, and it reads as a detail rather than as a warning.

So **a job id recorded at the moment a re-run was requested names the sample you were trying to replace.** Whoever requests the re-run usually writes down the id they were just looking at, which is the old one. The failure mode is exact and expensive: you read a stale `failure`, conclude the second sample came back red, and take the "reproducible, diagnose it" branch of a decision whose other branch — "intermittent, let it land" — was the correct one.

Resolve it the only way that cannot be stale: list the run's jobs (`GET .../actions/runs/<run>/jobs`, which returns the CURRENT attempt) and match on the job NAME, then read that id. A run whose `status` is still `in_progress` while the id you were handed is `completed` is this situation by itself, and a run-level `status: in_progress` is also why the log is unreadable (`run … is still in progress`), which looks like a permissions problem and is not.

Measured 2026-11-15 on PR #607 of `your-org/your-other-project`: the brief said "a deliberate SECOND CI sample was already triggered (run `43663503770`, job `132657840057`, re-run at ~01:55 UTC)". Job `132657840057` was attempt **1**, `conclusion: failure`, 01:32:05→01:44:15Z. The re-run was attempt **2** as job `132665596267`, started 02:05:04Z, still running when I inherited the brief, and it completed `success` at 02:17:07Z. Taking the brief at face value would have spent a diagnosis budget on a red that a green had already answered, and would have held a merge that was ready.

Two general shapes this belongs to. It is `[[verify-claims-against-artifacts]]` applied to an IDENTIFIER rather than to a status — an id is a claim about which artifact you are reading. And it is the same family as `[[a-launchers-error-message-may-postdate-its-irreversible-half]]`: a value captured at REQUEST time describes the world before the request, so re-resolve it at READ time. The sibling case is `[[an-inherited-environment-fact-is-a-stale-measurement]]`, which is about the measurement; this one is about the pointer to it.
