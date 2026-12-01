---
name: a-briefs-description-of-its-own-done-check-may-name-a-replaced-check
description: A handoff's prose about its own done-check can describe the predecessor the installed script replaced, so run the command on the done-check line and read ITS header rather than the brief's account of it
metadata:
  type: feedback
scope: global
---

A handoff file's `done-check:` line and the PROSE above it describing what that check asks are two
separate claims, written at different times, and only the line is executable. The prose ages the moment
the check is replaced, and it ages INVISIBLY, because a paragraph confidently explaining the gate reads
exactly like the gate.

Measured 2026-12-01 on your-extension-project wave-3 group G1a. The brief spent a whole section explaining that its
done-check "asks one question: has at least one of G1a's own files moved on `origin/main` since the
queue's base sha", named the file holding that base, and even recorded that the row had been controlled
at every label. Every word of that described
`your-extension-project-wave3-queue-done-check.sh`. The script actually on the `done-check:` line was
`your-extension-project-wave3-group-acceptance.sh`, whose own header begins "WHY THIS EXISTS. Its predecessor ... asked
whether at least ONE of a group's files had MOVED ... A file having moved is a MENTION, not evidence a
requirement was met", and which instead demands three states and one executable content criterion PER
LANE. Working to the prose would have been working to a requirement that no longer existed, and the
base-sha file it pointed at did not exist at all.

So RUN the command on the `done-check:` line the turn you inherit it, read its `--help`/header and its
real output, and treat the brief's description as a predecessor's measurement. Two tells that it has
aged: the prose names an input file that is not there, and the script's own comments explain why the
thing the prose describes was wrong.

The asymmetry is what makes this cheap to fix and expensive to skip: running the real check costs one
command and tells you the true definition of done, including which requirements are already satisfied by
somebody else — G1a's script named 2 of its 15 lanes as already satisfied with the measurement that put
them there, which no amount of reading the brief would have revealed.

Related: `[[a-declared-gate-command-may-never-have-been-run]]` ·
`[[an-inherited-environment-fact-is-a-stale-measurement]]` ·
`[[an-acceptance-gate-keyed-on-one-pull-request-makes-merging-one-shot]]`
