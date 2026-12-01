---
name: a-directory-only-ignore-rule-reads-unignored-until-the-directory-exists
description: git check-ignore on a path that does not exist yet answers NOT IGNORED for a trailing-slash pattern, so verify an ignore rule against a real directory
metadata:
  type: reference
  scope: global
---

`git check-ignore -q <path>` answers NOT IGNORED for a pattern ending in `/` whenever `<path>` does not exist, because a trailing slash matches directories only and git cannot classify a path that is not there.
The answer is byte-identical to "no pattern covers this", which is the wrong conclusion to draw while you are about to add one.

Verify such a rule against a REAL directory — `mkdir` a probe, check it, `rmdir` — and read a bare-path answer as unmeasured rather than negative.

Measured 2026-11-23: `mutate.py` refused six battery invocations because each `--copy-dir` sat inside a git worktree and was not ignored; the repository already carried `mutation-*-tmp/` at three separate `.gitignore` sites, so the whole fix was the NAME, not a new rule.
`git check-ignore` on the correctly-named path still said NOT IGNORED until the directory existed, which reads exactly like the pattern being absent and invites adding a second copy of a rule that is already there.

A harness that refuses to arm a mutant in a committable location is the rule working; the repair is to find the convention the repo already has — `grep -nE 'mutat|mutant' .gitignore` — before writing one. See [[never-arm-a-fault-in-an-auto-syncing-tree]] for why the refusal exists and [[a-mention-is-not-a-property]] for why a pattern's presence in the file is not a test that it covers your path.

A block of ignore rules whose patterns ALL match files leaves the directory form open, and a dispatched seat that writes its scratch into a directory beside its briefing then makes the tree untracked-dirty.
Measured 2026-11-26 in `your-org/your-project`: every pattern in the fleet-dispatch block (`/.handoff-*.md`, `/.dispatch*`) names a file, so this arc's own `.handoff-medley-artifacts/` was untracked, and the repo's `pre-push` hook — which refuses to run against a tree holding files it would check and not push — refused EVERY push from that worktree, for the whole life of the arc.
Fix it by adding the trailing-slash directory form (`/.handoff-*-artifacts/`) to the same block, never by deleting the seat's artifacts or committing them: the briefing names that path.
