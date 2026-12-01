---
name: an-inflight-verification-dies-with-its-seat
description: "a verification still running when a seat is retired usually loses its REPORTING, not always its process — the log stops with no exit line, so settle it on the OUTPUT FILE or the world either way: a handoff saying 'read its exit line' can name a result that will never exist, one saying 'it died, re-run it' can name a verdict already complete on disk, and a MUTATING child (a push, a merge) can finish minutes after the seat is gone"
metadata:
  type: feedback
  scope: global
---

A long verification launched by a seat **loses its REPORTING when that seat is retired**.
The log it was writing simply stops: there is no exit line, no failure, and no marker saying it was interrupted.

**The earlier wording of this memory said the run "dies", and that was overstated.** What reliably dies is the harness's account of it; the OS process may keep going and finish its work.
Measured 2026-11-23: a seat launched `git push`, the push exceeded the 120 s foreground budget because a pre-push hook runs the fast suite, the seat was then retired by its own dispatch, and the harness task reported exit `-1`. The push nonetheless COMPLETED minutes later — a successor polling `git ls-remote` twice watched the remote value move to the pushed sha while its own push was still inside the same hook.
So exit `-1` on a backgrounded task means *the task stopped being watched*, never *the command failed*, and the two are not distinguishable from inside the harness at all.

**For a MUTATING command this inverts the danger, so treat it as its own case.**
A verification that survives unwatched costs nothing; a push, merge, deploy, or migration that survives unwatched lands its side effect AFTER you concluded it had not. Concluding "it died with the seat" and re-running is then a second irreversible act, and for a merge or a deploy that is the expensive kind of wrong.
**Probe the WORLD, not the log, for anything that mutates:** `git ls-remote` for a push, the remote's own head for a merge, the deployed artifact for a deploy — a measurement the dispatching party cannot author. Poll it at least twice before concluding either way, because a single reading cannot tell "never landed" from "has not landed yet".

So a handoff that says *"its first half passed, read the run's own `=== END … EXIT=` line for the rest"* hands its successor **a result that will never arrive**.
The successor cannot wait for it either, because nothing is running any more.

**Settle liveness before reading a partial log, and never read a missing exit line as a verdict.**
Two measurements answer it and both are cheap: take **two size samples** of the log a half-minute apart, and ask **which process holds it open** (`lsof <log>`).
Identical sizes with no holder means the run is dead, and the honest next step is to **re-run it from a clean tree at the same commit** — not to infer a verdict from how far it got.
The partial log is still useful as a *progress* record (it says which stage was reached), and is no evidence at all about the stages after it.

**The repair is on the DISPATCHING side, and it is the half worth remembering.**
Either wait for the verification and hand forward its exit line as a FACT, or hand forward the instruction to re-run it — never a pointer to a log that is still being written by a process about to be killed.
A verification is only transferable once it has finished; in flight, it is not an artifact, and treating it as one costs the successor a full re-run plus the time spent deciding whether the absence meant failure.

Measured: a predecessor handed on a full check whose vitest half had passed (133 files / 3,213 tests) with its shell suites mid-run, naming the log and saying to read its exit line first.
The log ended mid-suite at 56,978 bytes with no exit line; two samples 35 s apart were identical and `lsof` found no holder.
Re-run from the clean tree at the same commit it passed in 3 min 23 s — exit 0, zero failures — so nothing had been wrong with the commit at all, and the only thing the pointer bought was the work of proving the run was dead.

**A SUBAGENT is the same class, and it bites at review time.** A retired seat takes its subagents'
transcripts with it, so a handoff naming one as the successor's counter-party — "SendMessage to that
id keeps its context; it has already read everything" — names something the successor cannot reach:
the send returns `No transcript found for agent ID`, which is true only because the spawning session
is gone. Name the review's CONTENT instead (the diff, the background, the questions that decide it,
and the evidence already taken), which a fresh reviewer can be given in one brief. Measured
2026-11-21: a handoff's named counter-party was a subagent of the seat that wrote the handoff.

**THE SAME EVIDENCE ALSO GOES THE OTHER WAY, so the probe is the OUTPUT FILE and never the log.**
A run killed by its seat may have already WRITTEN its result: the output lands, then the log's tail
keeps printing and the processes die mid-teardown, so a dead log and a complete verdict look
identical from the log's side. A handoff that says "re-run it, it died" is then an instruction to
buy a second panel for an answer already on disk. So before re-running, check whether the artifact
the run was asked to produce EXISTS and is complete on its own terms — for a review verdict, that
it echoes the pinned base and head over the expected files, which is what makes it valid evidence
rather than a truncated write. Only an absent or incomplete artifact licenses the re-run.
Measured 2026-11-21: a handoff said its third lens "died with the launching seat and must be
re-run"; its log stopped at 302,084 bytes and all four of its processes were gone, and its verdict
file had landed one minute earlier, 5,101 bytes, echoing the same base and head as its two
siblings and carrying three HIGH findings. Re-running it would have paid for all three again.

**WHETHER IT SURVIVES AT ALL IS DECIDED BY HOW IT WAS LAUNCHED, and both halves were measured in one session.**
Three review lenses launched as `nohup … &` inside ONE Bash tool call launched NOTHING that outlived
that call: all three children died with the tool's shell and not even their redirect files were
created. The same three launched as their OWN harness-tracked background calls ORPHANED to `ppid=1`
and kept running past the seat's retirement — the slowest was still alive thirteen minutes in, with
its run log growing 9,143 bytes across two samples 20 s apart, and its verdict file appeared about a
minute AFTER the dispatching seat was gone.
So "it flushed before the seat died" is the wrong account and the wrong lesson: nothing flushed, the
process simply outlived the seat. Infer neither direction — take the two log-size samples and ask
which process holds it (`lsof`), because a still-growing log means the work is CONTINUING and the
artifact is not there YET, which a single reading reports as "absent, re-run it".
The practical consequence for a dispatcher: launch each long child in its own tracked call (one
batched shell loses them all), and hand the successor the PROBE — the artifact's path plus the two
liveness samples — rather than a verdict about whether the run survived.
Measured 2026-11-25.

See [[verify-claims-against-artifacts]] (a status flag is not an artifact) and [[a-tail-window-is-not-a-failure-report]] (a report that cannot name its cause).
