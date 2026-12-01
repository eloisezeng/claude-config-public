---
name: a-half-deploy-finding-has-no-write-path-until-something-is-deployed
description: A finding whose harm needs two differently-aged participants (old client against new server, old disk under new code) has no write path until a first deploy exists, so measure "has this ever been deployed?" from outside — DNS or the hosting platform, with a control — before paying to fix it, and name the deploy at which it becomes reachable.
metadata:
  type: feedback
  scope: global
---

A review lens reasons over the diff and cannot see whether the world holds a SECOND participant for
the incompatibility it found. Half-deploy, rollback and migration-back-fill findings all share that
shape: the harm needs an old client talking to a new server, or a disk a previous release wrote, and
if nothing has ever shipped then neither exists and the write path is empty TODAY while being real
at a nameable future moment.

Measure it from OUTSIDE the repository, with a control in the same breath. A platform host that has
ever served gets a name: `nslookup <app>.fly.dev` answering NXDOMAIN, beside `https://github.com/`
answering 200, is a deployment measurement and `curl` returning `status=000` alone is not — that is
equally a blocked sandbox. The repository's own claim is only a claim: it may say "nothing is
deployed yet" in a requirement's `Unmeasured:` note and be months stale either way, so re-run it
rather than quoting it (`[[an-inherited-environment-fact-is-a-stale-measurement]]`).

The answer does not retire the finding, it DATES it. Say which deploy makes it reachable — the
first deploy creates the first client age in the field, so a bidirectional answer-shape
incompatibility bites at the SECOND — and file that as a lane with the measurement in it, because a
`declined` with no date reads as a dismissal to the next session. The same reading usually shrinks a
sibling finding at the same time: a migration back-fill cannot mislink a browser on a disk that does
not exist, so fix it on the merits and record that its population is a local or staging disk.

Do fix the cheap, local half anyway. "No write path today" licenses deferring a WIRE-CONTRACT
redesign in front of a one-shot merge; it never licenses leaving this arc's own new back-fill
guessing when refusing to guess costs four lines
(`[[a-gate-may-not-read-its-verdict-from-the-gated-party]]`).
