---
name: a-rerun-replays-the-original-event-payload
description: Re-running a failed CI job replays the event payload from when the event fired, so a gate reading the pull request body cannot see a body you edited afterwards — re-fire the event instead
metadata:
  type: reference
  scope: global
---
`gh run rerun --failed` replays the ORIGINAL event payload. A workflow step that reads
`${{ github.event.pull_request.body }}` therefore still sees the body as it was when the event
fired, so re-running it after editing the body fails again on exactly the same step, with exactly
the same message.

**Why:** the payload is part of the event, not a live read of the pull request. This is the same
shape as a watcher holding its boot config — [[an-armed-watcher-holds-its-boot-config]] — and it
reads as "my fix did not work" rather than as "the gate never saw my fix".

**How to apply:** get a fresh `pull_request` event. Closing and reopening the pull request produces
one, because `reopened` is in the default type set that a bare `pull_request:` trigger subscribes
to, and it costs no empty commit. Auto-merge is cleared by the close, so re-arm it afterwards.
Pushing a commit also works where there is something real to push.

Read the STEP conclusions before diagnosing any of this: a job stops at its first failing step, so a
missing `Repairs:` declaration at step 5 skipped the Convergence gate at step 6 and the
needs-the-suite decision at step 7, and the rollup job then failed at "report whether the sharded
suite passed" having never run a test — three red-looking facts from one editable line.
See [[a-jobs-first-failing-step-hides-the-steps-behind-it]].
