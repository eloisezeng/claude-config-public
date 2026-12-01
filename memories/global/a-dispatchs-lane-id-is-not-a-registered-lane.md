---
name: a-dispatchs-lane-id-is-not-a-registered-lane
description: handoff.sh can print a lane id while registering the lane NOWHERE, so the work has no ledger row and --close refuses as "never registered"; and it carries a lane forward only from the HANDOFF FILE's own `lane:` front matter, so a file without one MINTS A NEW LANE and leaves the inherited key open with nobody on it
metadata:
  type: feedback
  scope: global
---

A dispatch's printed lane id is a NAME, not a registered lane.
`handoff.sh` ended one dispatch with `lane=HANDOFF-32731529` in `<handoff>.md.dispatch`, and that id existed nowhere else: grepping it across all of `~/.claude/ops/` returned exactly one hit, the dispatch record itself.
There are TWO places it should have appeared and neither had it.
Dispatched lanes register as directories under `~/.claude/ops/dispatches/`, and `--close` looks only there; ordinary lanes are files under `~/.claude/ops/lanes/` and close by editing the file.
The work was therefore invisible in the open-lane ledger, which is the artifact answering "is anybody doing this?", and `--close HANDOFF-32731529 completed` refused with "no open dispatched lane ... already closed, or never registered".
The shape of the id is the tell: every genuinely registered dispatch is `HANDOFF-<slug>-<8hex>`, so a bare `HANDOFF-<8hex>` with no slug is a registration that did not happen.
Check for the registration after dispatching rather than trusting the printed line, and write a lane file by hand when it is missing.

The second half is why that gap survives unnoticed.
`--close <lane> completed` refuses unless given `--lesson=<slug>` or `--lesson='none: <reason>'`, so a close is easy to attempt and fail.
A successor seat reported to me in writing that it had closed this lane "completed with its done-check passing"; the file read `status: open`.
It was right about the two lanes it actually owned, so the report was 2-of-3 correct, which is the hardest shape to catch — a wholly wrong report gets checked, a mostly right one gets believed.
Read the lane file's own `status:` line before believing any close, including your own, and grep with FILENAMES (`grep -H`) because a multi-file `grep '^status:'` prints bare values whose order you will misattribute — I misread exactly that and briefly claimed the statuses were inverted when they were not.

The third half is the one that costs a whole arc, and it is the UNREGISTERED lane's revenge one dispatch later.
`handoff.sh` decides which lane to carry forward by reading the HANDOFF FILE's own front-matter `lane:` value, not from the dispatching seat's `CLAUDE_HANDOFF_LANE` or from anything it was told: the two `rec_put ... lane_file_key` sites write `lane:<that value>` when the file declares one and the literal `none` when it does not.
A handoff document with no `lane:` front matter therefore MINTS A NEW LANE instead of moving the old one, and the dispatch still prints "dispatched" and reads `state=verified`.
Measured 2026-11-18: a seat dispatched on lane `2026-11-18-phone-polish-brief-02281917` — a key with no lane file and no `.dispatch` record at all — handed the work onward, and the record came back `lane_file_key=none` with `lane=2026-11-18-phone-polish-handoff-implement-70ce9b2d`.
The inherited key then sat in the startup listing under "Open, no session on it — nobody is doing this work" while the work ran live under the new key, which is the state the ledger's own README calls its worst: a session picking it up redoes finished work.
**The front-matter line is NOT the remedy, and measuring it is the only thing that works.**
A `lane:` line in the handoff document gets READ and still does not move the lane.
Measured 2026-11-23 across FOUR consecutive hops of one arc, every one of them the same: `brief-6.md` carried `lane: brief-5-989ec037` and its record came back `lane_file_key=lane:brief-5-989ec037` beside `lane=brief-6-2833b41d`; `brief-7.md` carried `lane: brief-6-2833b41d` against `lane=brief-7-0daa4a6c`; `brief-8.md` carried `lane: brief-7-0daa4a6c` against `lane=brief-8-78e6123e`.
So the value was parsed, recorded, and ignored every time — a new lane was minted at each hop, and each hop left its predecessor open with a retired seat on it, four deep.
The rate is the argument here: this is not an occasional slip to watch for but what the dispatcher does on every hop, so the disposal is a routine step of dispatching rather than an exception.
A dispatch message reading "dispatched" and `state=verified` says nothing about which lane it landed on.

So write the `lane:` line (it records the intent and it is what the record echoes), but never treat it as having moved anything.
**Read BOTH `lane_file_key=` and `lane=` out of the dispatch record after every dispatch and compare them.**
When `lane` is not the key named by `lane_file_key`, the lane did not move: dispose of the inherited lane explicitly as `superseded` naming the lane that replaced it — the one disposition that does not pretend the work stopped — and do it in the same turn, because the next hop adds another orphan.
The `none` case from 2026-11-18 is just the sub-case where the file declared nothing; the defect is the same when it declared correctly.

**The same missing front matter also survives the CLOSE, which is where it becomes visible to everyone else.**
`handoff.sh --close` writes the disposition into the `.dispatch` record and removes the `dispatches/` symlink regardless, so the close genuinely succeeds — but it then declines to write a `status:` into the handoff file and says exactly why: the file "carries no `lane:` line with a `status:` line or a closing `---` to put one under, so a status written here would either invent a lane file or land at the end of prose", and it warns that "every listing still reads this file as open work".
That sentence is easy to lose, because the close also prints a long advisory naming every other seatless open lane in the repository, so a `| tail -N` of the close shows the advisory and not the warning.
Measured 2026-11-29: two `briefs/*.md` handoff files, both dispatched as lanes and both correctly closed in their records, still read `NO-STATUS-LINE` through `lane_status_is_closed`.
The repair is four lines prepended to the brief — `---`, `lane:`, `status: completed — <what landed>`, `pointer:`, `---` — after which the ledger's own reader says CLOSED. Prepending them does not disturb a `done-check:` line further down.
Give every handoff file that front matter when you WRITE it, and read the close's own output from the top rather than its tail.

See [[ops-lane-ledger]] for the ledger's rules, [[verify-claims-against-artifacts]] for the general form, and [[a-seat-closing-its-slice-can-strand-the-whole-arc]] for the other direction of this failure, where a close that DOES happen closes too much.
