---
name: never-arm-a-fault-in-an-auto-syncing-tree
description: A directory with an auto-commit/auto-push hook will publish any deliberately-broken file you leave in it — mutate a COPY and parameterize the tool under test by path
scope: global
metadata:
  type: feedback
---

Mutation testing, fault injection, and "comment out the guard and see if a test notices" all work by
leaving a **deliberately wrong file on disk** for a few seconds. In a directory that auto-commits on
a hook — `~/dotfiles/claude` commits AND pushes on every Stop — those few seconds are enough.

Measured 2026-08-21: while proving a pty suite could kill `exec /usr/bin/false`, a sync fired inside
the mutation window. Commit `63e1448` shipped `exec /usr/bin/false` in place of
`exec "$CLAUDE" agents --cwd "$cwd"` **to origin/main**, and the installed copy at `~/.claude/bin/`
was mutated with it. The mutation run itself was correct and the restore was byte-identical; the
damage was entirely in what a background hook captured in between.

**How to apply.** Make the tool under test take a PATH, then point it at a copy:

- Parameterize the suite (`$FLEET_BIN`, `--binary`, an env var) and **refuse to run without it** —
  a fallback to "whatever is installed" is how a suite comes to test a different file than the one
  under review, which is its own defect class.
- Copy → `sed` the copy → run against the copy → assert the tracked file is unchanged, in the same
  script. `mutate.sh` does exactly this, and it fails loudly when the expression matches nothing,
  because an unarmed mutant always survives and reads as a passing test.
- If a fault genuinely must be armed in place, disable the hook first and re-enable it in a `trap`.
- **`git checkout --` is not a restore for a file git does not know, and it fails QUIETLY enough to
  stack mutants.** A new file you have written but not committed has no HEAD version, so the disarm
  exits non-zero with `error: pathspec '<file>' did not match any file(s) known to git` — one line,
  easily lost under a test run's output — and the mutation stays. Measured 2026-11-03: three mutants
  armed in sequence against a brand-new watchdog module, every restore silently refused, and the
  third mutant's reported kills were measured against a tree carrying all three, so its attribution
  was worthless until re-measured. Either COMMIT the file before arming anything in it, or snapshot
  it (`cp` to a scratch path) and restore by copying back — and in both cases verify the restore
  rather than assuming it: `git diff --quiet <file>` for a tracked file, matching `shasum -a 256`
  against the snapshot otherwise. The general rule is that a disarm is a step that can fail, so it
  needs its own assertion exactly like the arm does.
- **The same verb fails in the OTHER direction on a tracked file holding uncommitted work, and
  there it succeeds silently.** `git checkout -- <file>` restores the file to HEAD, so it discards
  the mutant AND the task's own unstaged additions in one stroke, exit 0 and no output. Measured
  2026-11-19: disarming a mutant that way deleted a newly written exported function from a tracked
  `counting.ts` while reporting nothing, and the loss surfaced only because the next thing run was
  a `grep -c` for that function's name. The `git diff --quiet <file>` verification above is BLIND to
  this case by construction — the file legitimately differs from HEAD for as long as the work is
  uncommitted, so it reads dirty whether the restore worked or not. So the snapshot-and-copy-back
  form is the only one that is correct in both directions, and the assertion that proves it is
  `diff -q <file> <snapshot>`, never a comparison against HEAD.
  **The cheapest fix is to make the harness REFUSE the case rather than survive it**: before arming,
  check `git diff --quiet -- <path>` and decline the mutant when the path carries unstaged work,
  naming it. That is mechanical, it needs no discipline from the caller, and it closes the class the
  two remedies above only mitigate. It matters because **the harness's own verdict is no signal
  here** — the test really does fail with the fault armed, so the battery prints KILLED while the
  subject is being destroyed, and the report looks like success. Measured 2026-11-24: a mutant
  renaming a glossary heading in `CONTEXT.md` reported KILLED, and the restore deleted the
  unstaged glossary entry the test existed to pin; the only symptom was a clean `git status` where
  an edit had been.
- **Look for the copy the suite already makes.** A shell-function test often LIFTS the function out
  of the script under test into a scratch file (`sed -n '/^fn() {$/,/^}$/p' "$SCRIPT" > "$tmp/x.sh"`)
  so it can be called directly. That extraction is the mutation target, and it is already outside
  the synced tree — so the negative control costs nothing and arms nothing. I reverted a hook in
  place to prove a one-line parse fix was load-bearing, with a sync watcher committing every ~6
  minutes, while the suite three lines away was already testing that exact function through a copy.
  The commit that landed happened to catch the restored file, which is luck and not a method.

**Auditing after the fact:** `for c in $(git log --format=%h -N -- <file>); do git show $c:<file> |
grep -q '<mutant>' && echo $c; done`. Check the remote too — an auto-push means the window is not
local, and repair it with a commit rather than a force-push, so the record shows what happened.

The general form: **a background process that snapshots your working tree turns every transient
intermediate state into a published artifact.** The same reasoning applies to a half-written config,
a credential pasted in for one test, and a `.only` left on a test.

**The CLEANUP is the destructive step, and it is the half that is easy to miss.** Arming the mutant
feels like the risky act, so attention goes there; the loss happens on the way out. `git checkout
<file>` reverts to HEAD and **cannot tell your fix from your mutation** when both are uncommitted,
so a one-word cleanup silently deletes the work the mutation was proving. The suite then goes green
on the OLD assertions and the green reads as success (measured 2026-11-02: four accepted review
fixes destroyed by one `git checkout` of the file they were in, with 65 tests passing immediately
afterwards — the previous commit's 65). Two rules follow. **Commit the fix BEFORE arming anything**,
so the worst a cleanup can do is restore a known-good commit. And **never clean up with a command
whose unit is the file** — restore from the copy you made, by path, and verify the hash you recorded
before the mutation.

**COMMIT the fix before arming anything, because `git checkout -- <path>` restores the INDEX, not your work.** Measured 2026-11-17: a mutation harness that armed each mutant with a text edit and restored with `git checkout --` was run while the fix under test was still uncommitted, so the first restore deleted the fix outright and all three mutants then "SURVIVED" — against the unfixed file, which is the one state where survival means nothing. The tree read clean afterwards, so nothing flagged it; only re-reading the file showed zero hits of the new fixture. Commit first, then mutate, then let the restore be a restore. The second lesson from the same run: a mutant can be **unobservable by construction** — forcing one predicate true was invisible to the case under test because an earlier branch returned before that predicate was ever read (`[[a-surviving-mutant-may-mean-the-property-is-unobservable]]`), so prove a mutant ARMS where the consumer reads before believing a survival (`[[a-mutant-must-arm-where-the-consumer-reads]]`).

Related: [[stage-immediately-verify-commits-from-the-object]], [[verify-claims-against-artifacts]],
[[isolate-agents-that-mutate-the-tree]], [[config-sync-commits-onto-detached-head]].
