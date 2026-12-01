---
name: a-features-lower-half-may-already-be-on-main
description: A long-lived feature branch's apparently-own new file can already be on main, because features land in layers — so settle a review finding's scope by the introducing commit's ancestry of BASE, never by file membership in the diff
scope: global
metadata:
  type: feedback
---

Features land in LAYERS, so a file that reads as your branch's own — a new test file named for the
very feature you are shipping — may have merged months ago. Settle a finding's scope by COMMIT
IDENTITY, not by file membership: `git log --diff-filter=A -1 --format=%H -- <path>` for the
introducing commit, then `git merge-base --is-ancestor <that> <BASE>`. Run that whenever no finding
carries a line number, because the line intersection then degrades to file membership, which
over-approximates in exactly this case — and run the ancestry check from an explicit range, since a
bare `git log -- <path>` searches from HEAD and will happily hand you a commit from either side.

The payoff is two-sided. It keeps a pre-existing defect out of a round that would be widened and
re-opened by fixing it, and the SAME measurement often explains the user's original report: mine
found that the captions adapter's sampler and apply path had been on `main` since 2026-08-31 while
`toggleCaptions` was not, which is precisely why the user said "I thought we worked on turning off
captions as an option, but I don't see that button" — the machinery had shipped and the button had
not (measured: 8 findings, 6 in scope and 2 pre-existing, the 2 sitting on a commit three months
older than the branch).

So when a user reports a feature as missing rather than broken, ask which LAYER is missing before
assuming none of it shipped. Related: [[triage-review-findings-by-intersecting-cited-lines-with-the-diff]],
[[a-pinned-review-range-may-contain-already-reviewed-work]].
