---
name: a-recorded-sha-must-come-from-rev-parse
description: a 40-character sha typed into a handoff, lane file or runbook is unverifiable by eye and git rev-parse ECHOES an unknown one back unchanged, so the fabrication propagates into --reads-sha and --pin flags and only a command that RESOLVES a range refuses it
metadata:
  type: feedback
scope: global
---

A long sha in a document is believed, not checked: nobody compares 40 hex characters by eye, and the probe people reach for cannot refute it either — `git rev-parse <40-hex>` prints an unknown sha straight back, exit 0, because a full-length hex string is already a valid object NAME.
`git cat-file -t <sha>` is the probe that answers ("could not get object info"), and `git rev-parse <short>` is what produces a correct one.

Measured 2026-11-24: a lane file recorded a round's commit as `d204dc256b4e9ce08fdd2a5f3bd4a4e0e7bd0b55`, which is not a commit in that repository at all — the real sha of `d204dc256` was `d204dc256afb9d3dc028cf92843adfd3cc3a5734`. The correct 9-character prefix with a fabricated tail is the characteristic shape, and it had already been passed to three review lenses as `--reads-sha`. Nothing refused it for two sessions. What finally did was `loop.py close-round --range <base>..<head>`, because resolving a RANGE needs both ends to exist.

The lenses read the right tree anyway, for a reason that is luck rather than design: they read the WORKING TREE, which happened to be clean at the abbreviated commit, and their prompts cited the abbreviation. A tool that actually fetched `--reads-sha` would have failed, or worse, reviewed a different tree while reporting the recorded one.

So: every sha written into a durable artifact is produced by `git rev-parse <ref>` in the same command that writes it, never typed or copied from a previous document; prefer the ABBREVIATION plus the subject line, which a reader can check against `git log`; and give any flag that names a commit a resolution step (`cat-file -e`, or a range) rather than accepting the string.
Related: [[a-recorded-diff-must-pin-its-abbrev-length]].
