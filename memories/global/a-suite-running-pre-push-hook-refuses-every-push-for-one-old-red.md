---
name: a-suite-running-pre-push-hook-refuses-every-push-for-one-old-red
description: "A pre-push hook that runs the test suite refuses EVERY push once any red exists, and names itself rather than the row — so run the hook's own check directly, read its exit status, and ask whether the red predates your commit, because the same red will also refuse the real merge gate"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

A `pre-push` hook that runs the repository's checks turns ONE pre-existing failing row into a refusal of every push from that branch, and its message names the HOOK, not the row: `pre-push: the fast check failed (exit 1). pre-push: nothing was pushed.` Read as written, that reads like "your commit broke something" and invites either a hunt through your own diff or a quiet `--no-verify` habit.

**Why:** the hook speaks for the whole suite over the files on disk, so its verdict is an aggregate with no attribution in it, and nothing in the refusal distinguishes a red your commit minted from one that was already there. Measured 2026-11-25: a push was refused, the hook's own `scripts/ci-local.sh --fast` run directly read `EXIT=1` with `1 failed, 2836 passed` — one saved-recording row — and that same row FAILED at the previous commit in a detached worktree, so the commit being pushed had not caused it. The web half of the same check was green at 6,685 tests.

**How to apply:**
- Run the hook's own command yourself and capture `ec=$?` immediately, never off a `;`-joined line. The aggregate refusal is not a failure report; the check's own output is.
- Re-run the failing row at the PREVIOUS commit, in a detached worktree (`git worktree add --detach <dir> <sha>`), before reading it as yours. A red that reproduces there is inherited and belongs to whichever task owns that subject.
- Ask what the REAL gate runs. Where the merge gate runs the same suite (usually a superset) on the head it merges, an inherited red is **merge-blocking**, not a nuisance: it must be dispositioned in writing — fixed, or deliberately re-accepted — and discovering it at merge time is the expensive outcome.
- `--no-verify` on a FEATURE branch bypasses no gate when the gate is a separate merge script that computes its own verdict, so it is a legitimate documented escape; it is still an override, so state the reason and name the one red every time rather than repeating it silently. Never reach for it on the default branch.
