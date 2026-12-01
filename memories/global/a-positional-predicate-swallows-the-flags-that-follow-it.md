---
name: a-positional-predicate-swallows-the-flags-that-follow-it
description: A CLI that ends option parsing at the first non-flag word turns every later --flag into an argument of the predicate, so the deadline you passed is never read and the tool runs at its defaults.
metadata:
  type: reference
scope: global
---

A wrapper whose parser ends at the first non-flag word (`*) CMD=("$@"); break ;;`) treats everything
after that word as the command — so a predicate written as a LEADING positional swallows every flag
that follows it. Measured on `~/dotfiles/claude/bin/wait-until`: `wait-until "grep -q PWEXIT <log>"
--timeout=600 --interval=15` built the command `grep -q PWEXIT <log> --timeout=600 --interval=15`
(zsh word-split the quoted string first), which grep refuses for two unknown options, so the
predicate could never become true — and the wait ran at the DEFAULTS, `TIMEOUT=3600` / `INTERVAL=20`,
rather than the 600 s I believed I had set. Pass the predicate after `--`.

Three things make this class expensive rather than merely wrong:

- **The failure is silent and it fails LONG, not short.** A swallowed deadline reverts to a default
  that is usually the largest value the tool permits, so the symptom is patience, not an error —
  exactly the shape of `[[a-briefs-cause-plus-wait-is-a-hypothesis-you-can-sit-inside]]`.
- **The harness's own timeout masks it.** The Bash tool gave up at 600 s and BACKGROUNDED the wait,
  which reads as "my 600 s deadline fired". It had not: the loop was still spinning 24 minutes later
  on course for an hour, and retiring the seat would have orphaned it
  (`[[a-retiring-seat-leaves-its-wait-loops-armed]]`).
- **Only the live argv shows it.** `pgrep -fl <tool>` prints the flags sitting inside the command
  where the predicate's arguments go. No output from the tool says so. Probe the argv the process
  runs (`[[probe-the-argv-the-process-runs]]`).

The control that discriminates must make the predicate FAIL on the extra flags. A predicate of
`true` passes either way, because `true` ignores its arguments — a second measurement that happens
to be green, not a control (`[[a-control-must-match-the-probes-shape]]`).

This is the mirror image of `[[an-optional-value-flag-eats-the-next-positional]]`: there a flag ate
a positional, here a positional ate the flags. The general rule is that any argument vector mixing
positionals and flags has an ORDER contract, so read the parser rather than carrying a habit across
tools — and read the artifact directly instead of inferring a wait's verdict from how long it ran
(`[[absence-needs-a-probe-that-could-see-presence]]`).
