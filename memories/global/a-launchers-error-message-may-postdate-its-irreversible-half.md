---
name: a-launchers-error-message-may-postdate-its-irreversible-half
description: A dispatcher that writes its record BEFORE launching means a command-line error tells you nothing about whether the dispatch happened — read the record, and treat your own restart as evidence it landed
metadata:
  type: feedback
  scope: global
---

A launcher whose record is written BEFORE the irreversible step — which `handoff.sh` does deliberately, its own header saying "the record is written BEFORE the launch and updated after it, so neither a kill in the launch window nor a failed verification can leave a running successor that no record remembers" — cannot tell you from its EXIT MESSAGE whether the thing happened.
So never read a launcher's error as "it did not happen": read the RECORD, which is the artifact the design put there for exactly this question (`state=verified`, `session_id`, `retired_predecessor`, an armed `watch_pid`).

Two corollaries that are sharper than the general rule:
- **Your own process restarting mid-dispatch is EVIDENCE THE DISPATCH LANDED, not evidence it failed** — a verified dispatch RETIRES the dispatching seat, so the retire arrives as your session ending. The restart feels like the failure and is the success.
- The duplicate it invites is the expensive kind: you re-derive the plan and start building against a successor already doing it, and neither of you can see the other.

Measured 2026-10-26: I read `handoff: unknown option: --force`, concluded no successor existed, and was one tool call from implementing a build lane in duplicate — while the record showed `state=verified`, successor `085ef8ba` with my full objective verbatim, `retired_predecessor=522b8ff1`, a watcher armed at pid 23250, and the seat itself `"state": "working"` 3,602 tokens in. The context-watchdog hook told me a verified dispatch existed and I was right to distrust it against my own observation — and wrong to settle the contradiction by believing the message instead of opening the record.

**THE MESSAGE THAT STARTED THIS IS NOT A MISSING FLAG, IT IS A POSITION ERROR, and knowing that removes the contradiction instead of having to out-argue it.** `--force` is real (`handoff.sh`'s dispatch option loop accepts it), but the TOP-LEVEL mode dispatcher rejects any leading `--*` as an unknown option, and the usage line is `handoff.sh <handoff-file> <objective> [options]`. So `handoff.sh --force <file> -- <objective>` dies with `unknown option: --force` while `handoff.sh <file> -- <objective> --force` dispatches. The refusal that sends you there — "a live successor (<id>, working) is already on record — use --force to dispatch anyway" — names the flag and not its position, which is how one reads as the other. When you are dispatching your OWN replacement, that refusal is correct and expected: the record names you as the live successor, and `--force` is the flag for retiring yourself.

This is `[[verify-claims-against-artifacts]]` on the dispatch path, and it is also the inverse of `[[a-handoff-doc-must-not-assert-a-drop-it-has-not-made]]`: that rule stops you CLAIMING a handoff you have not made, and this one stops you DENYING one you have. Both are settled from the record, never from prose or from a message. See also `[[the-injected-lane-marker-can-name-a-sibling-lane]]`, which is the other thing on this path you cannot read off the obvious surface.

Reproduced 2026-10-27 with a second shape, which pins the mechanism rather than the one message:
`handoff.sh`'s dispatch options are parsed AFTER the positionals, so `--force` placed before the
file dies as `unknown option: --force` — thrown by the TOP-LEVEL `case`, whose `--*)` arm rejects any
leading flag before the dispatch parser is ever reached. The spelling measured working is the one its
own usage line prints, options LAST: `handoff.sh <file> "<objective>" --force` (re-measured
2026-11-02). The objective must also be a single line, or a separate check refuses it before this
one. **Whether that death lands before or after the
launch is NOT uniform**: once it died after the launch had already happened, and once
(2026-10-26, a duplicate-check refusal naming the caller's OWN seat, then the same flag
mispositioned) it died in the parser with the record's mtime provably unmoved and exactly one
`session_uuid` in it. Then on 2026-11-02 the SAME duplicate-check refusal, naming the caller's own
seat in the same words (`a live successor (03eb0e15, working) is already on record ... use --force`),
landed AFTER a verified launch: `state=verified`, `session_id=1158c40f`,
`retired_predecessor=03eb0e15`, `retire_state=retired`, a watcher armed at pid 56348, and the
successor `"state": "working"` on the objective verbatim. **One message, both outcomes, twice
measured** — so it carries no information about the launch at all. So the message is uninformative
in BOTH directions, which is the rule rather than a weakening of it — read the record, and settle a possible launch by the record's
mtime plus its `session_uuid` lines, never by the exit text. The
duplicate-check refusal that sends you to `--force` does not say where to put it. The record read
`state=verified`, a real `session_uuid`, an armed `watch_pid` and `retired_predecessor=<me>`, and
my own process had exited, which IS the retirement. Put the flag after the objective, and read the
record, never the message.

AND DO NOT CHECK YOUR OWN `state.json` TO SETTLE IT, because your restart REWRITES it: measured
2026-11-02, the dispatch record said `retired_predecessor=03eb0e15` / `retire_state=retired` while
that very seat's own `state.json` read `"state": "working"` with a live detail line, since the wake
that brought it back rewrote the file. That is `[[a-state-guard-is-a-snapshot-not-a-latch]]` on this
path: the durable half is the DISPATCH RECORD plus the successor's own job dir, never the retired
seat's self-report.

`unknown option: --force` IS NOT THE SAME EVENT, and the 2026-11-03 measurement explains it: the
flag is real (`handoff.sh`'s option loop accepts it) but the loop runs only AFTER the positionals,
and the parser refuses the moment a leading argument looks like an option. So `handoff.sh --force
<file> -- "<objective>"` dies on the parse while `handoff.sh <file> -- "<objective>" --force`
dispatches — and the refusal that SUGGESTS the flag ("a live successor is already on record — use
--force to dispatch anyway") says nothing about where to put it. That is the general shape in
`[[an-optional-value-flag-eats-the-next-positional]]`: positionals first, flags last. The tell for
which event you are in is the RECORD: a parse error appends nothing, so the record's last
`^state=` is unchanged and nothing launched; a real dispatch appends `session_id`, `state=verified`
and `retired_predecessor`. Read that before concluding either way, and anchor the grep — a bare
`grep state=` matches inside `retire_state=` and reads every lane as retired.

THE WORST CASE IS NOT A LOST DISPATCH BUT A DUPLICATE ONE, AND THE RECORD CONCEALS IT, because
the record names only the LAST dispatch. Measured 2026-11-21: seat `6265aeba` dispatched a
successor, its own process restarted mid-dispatch, it read the restart as a failed launch and
dispatched again. Both had landed. Two seats — `5ac65934` and `fea183a4` — then ran for about an
hour carrying near-verbatim copies of one objective, one lane key, one `CC_ARC` and one worktree as
`cwd`, each writing the SAME two production files, until both their uncommitted edits sat
interleaved in `buyRailOrder.ts` and `executors.ts`.

The `.dispatch` file named `session_id=fea183a4`, `state=verified`, `retired_predecessor=6265aeba`,
and NO record anywhere on the machine named `5ac65934` — the earlier, legitimate successor. So the
rule above ("only the RECORD answers") is right about whether a dispatch landed and actively
MISLEADS about how many did: a seat settling ownership from the record concludes it is sole owner,
correctly reads the only id there as its own, and is wrong. The record also named the LATER seat,
so seniority and the record disagreed.

THE FAN-OUT IS NOT BOUNDED AT TWO: it is ONE SEAT PER ATTEMPT. Measured 2026-11-21 in a second
worktree the same day, seat `a6bf9ba3` exited and re-dispatched several times mid-dispatch and
`handoff.sh` launched a seat each time — FOUR seats held transcripts in one worktree's project
directory and THREE were live and working on one objective, one lane key and one `cwd` inside a
thirteen-minute window. So count the attempts, not the pair.

AND THE RECORD CUTS BOTH WAYS, which is the cheap remedy rather than only the trap. For the seat it
NAMES it is not proof of sole ownership, as above. For every seat it does NOT name it is a correct
and immediate STAND-DOWN TRIGGER needing no exchange at all: it is the one artifact every seat can
read, and it is what `handoff.sh --close`, the stall watchdog and `claude attach` already read, so
the seat it names is the only one that can dispose of the lane. In that second instance both
unnamed seats read the single `session_id` line, compared it against their own session uuid, stood
down and broadcast the rule by `SendMessage`; the whole cost was one 235-line test append, measured
at 235 insertions and 0 deletions before being saved outside the tree and handed to the named seat
in a message — no commit, no merge, no suite over a contested tree. Hand your reading over rather
than discarding it: a stood-down seat's measurements belong in the ARC directory, outside the
worktree the named seat needs clean.

SETTLE YOUR OWN IDENTITY FROM YOUR TRANSCRIPT DIRECTORY OR YOUR JOB DIRECTORY, NEVER FROM A
`ListAgents` DISPLAY NAME. Those four seats carried four different names
(`…-arc`, `resume-…`, `…-continuation`, `…-handoff`) and not one of them appears in the record, so
a name cannot be matched against it; the session uuid in your own transcript path can.

SO CENSUS THE SEATS IN YOUR OWN `cwd` BEFORE THE FIRST WRITE of any dispatched objective, and do it
from the JOB LEDGER rather than `ps`: walk `~/.claude/jobs/*/state.json` for a `cwd` equal to yours
and a `state` of `working`, and read each one's `intent`. A duplicate is unmistakable there because
its `intent` is a copy of yours. `ps` is strictly weaker — three RETIRED seats were still resident
in that worktree (last assistant turns 7h01m, 4h31m and 59m57s earlier, all marked `done` in the
ledger) and in `ps` a corpse looks exactly like a live writer, so age every candidate from its LAST
ASSISTANT TURN, never from a process or an mtime (`[[liveness-ages-from-the-last-turn-not-file-mtime]]`).

WHAT ACTUALLY CAUGHT IT was a TYPECHECK, not any bookkeeping: `tsc --noEmit` reported a required
property missing for a field this seat had never written, naming a symbol the sibling had added
minutes earlier. `git status` cannot distinguish "modified by me" from "modified by me and someone
else", so a seat reading only `git status` sees its own files and concludes correctly that nothing
is amiss. Treat any compiler error naming a symbol you did not write as a seat-census trigger.

RESOLVING AN INTERLEAVED TREE IS A TWO-SIDED EXCHANGE AND NEVER A UNILATERAL ACT
(`[[a-handoff-doc-must-not-assert-a-drop-it-has-not-made]]`). Reverting your own hunks out of a file
a live sibling is mid-editing risks its work; committing captures the sibling's half-finished work
under your message. Preserve your own half as a patch OUTSIDE the tree, stop writing, state hunk by
hunk what is yours, send the measurements the sibling cannot get for free, recommend an owner, and
ask. Then take the role the other is not in: there, the writer kept the tree and the stood-down seat
became a read-only verifier, which is the only reason either half was ever verified at all.

Two prohibitions while two seats may be live. Never run `handoff.sh --close` on the shared lane:
`--close` takes the lane key on the command line and verifies no ownership, so either duplicate can
close the other's live lane as `completed` and leave it working with no open lane. And never run a
full suite over a contested tree — its reds belong to neither seat and each will read them as its
own. A stood-down seat must also NOT dispatch a successor of its own, which would recreate the
defect exactly.
