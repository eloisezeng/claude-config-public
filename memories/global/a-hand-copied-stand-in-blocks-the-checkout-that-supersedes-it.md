---
name: a-hand-copied-stand-in-blocks-the-checkout-that-supersedes-it
description: A file hand-copied into a working tree to stand in for one not yet committed refuses the later checkout that would bring the real one, and git's refusal names the path without naming the cause
scope: global
metadata:
  type: feedback
---

A file you hand-copy into a working tree — a mutation copy, a scratch checkout, a sandbox — to
stand in for something that is not committed yet is UNTRACKED there.
The moment that same path becomes tracked at a later commit, `git checkout <sha>` refuses with
`error: The following untracked working tree files would be overwritten by checkout:` and names
the path.
The refusal reads like a dirty tree and it is the opposite: it is your own earlier convenience,
now superseded by the real thing.

**Why:** the stand-in and the committed object usually have identical content, so the refusal
protects nothing and blocks everything. Worse, a `checkout` whose stderr you piped reports the
PIPE's exit status, so the refusal can read as a success and the next measurement runs at the
wrong commit — a mutation baseline taken one commit stale fails for its own reasons and is
byte-indistinguishable from a kill.

**How to apply:** before removing a stand-in, HASH it against the committed object
(`shasum -a 256 <copy>` against `git show <sha>:<path> | shasum -a 256`) and say the two are
equal, so the removal provably loses nothing; only then remove it and check out. Capture the
checkout's status with `ec=$?` on a line of its own and read `git rev-parse HEAD` back rather
than believing the command. Afterwards the copy carries no stand-in at all, so the next
re-pointing is not refused — which is itself worth recording for the next session.

Related: [[a-mutant-must-arm-where-the-consumer-reads]],
[[a-control-must-match-the-probes-shape]], [[git-checkout-is-not-a-restore]].
