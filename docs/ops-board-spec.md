# The derived ops board

## The problem, measured

The operational ledger records that a lane is open; it does not record *who is owed the next move*.
One word, `open`, covers four different situations: the lane is waiting on a human decision, it is engineering nobody has started, a live seat is building it right now, or it was finished on the default branch and nobody wrote that down.
A report built from the ledger alone therefore tells the reader that questions she has already answered are still hers.
Separating those situations by hand for one project's 104 lanes took a subagent 11.6 minutes and about 348,000 tokens, which is why it is worth deriving.

## The classes

| Class | Meaning |
|---|---|
| A | needs the owner — an open question with no recorded answer |
| B | engineering now, unowned — nothing left to decide, no live seat |
| C | owned by a live seat |
| D | decided, done or obsolete on the default branch |
| E | blocked on something outside the work (a credential, a human's hands, an unbuilt slice, a deliberate park) |
| UNCLASSIFIED | no mechanical signal decides it; the reason names the absent signal |

A class is reported only when a source that MOVES evidences it.
Nothing is inferred from a lane's prose, and nothing is guessed: `UNCLASSIFIED` with a reason is the correct answer whenever the evidence is absent, and on today's corpus it is the most common one.

## Sources, and the one source that is forbidden

Every input is read at run time from a source that changes without anybody editing a lane:

1. The lane file's front matter, through the single reader `hooks/lib/lane-status.sh` — never a second parser.
2. The lane's dispatch record (`<lane>.md.dispatch`), for the seat id, the recorded dispatch state, a disposition, and a hand-off onward.
3. Live seats, through `handoff.sh --status`, which is the one seat reading on this machine.
4. The repository's recorded decisions, read at the default branch's tip (`git show origin/main:<decisions file>`), never from a working tree.
5. Merged and open pull requests, through `gh`.

A seat's `state.json` `detail` is **not** a source. It is prose the seat writes about itself, it goes stale the moment the seat is woken, and a board that read it would be taking its verdict from the party it is judging. Only the seat's `state` is read.

## The decision table

The classification is one pure function over one record of required fields, so that it can be property-tested and mutated without a lane, a seat or a network. The ORDER is part of the contract: an earlier row wins, and a mutant that reorders two rows must be killed by a test.

| # | Condition | Class | Evidence printed |
|---|---|---|---|
| 1 | `lane_status_is_closed(status)` | *not on the board* | the status's first token |
| 2 | status's first token is `decided` | D | the status line's prose tail, which names the decision |
| 3 | a dispatch record names a seat that `handoff.sh --status` lists as `working`, and no later record hands the lane onward | C | the seat id and its live state |
| 4 | a dispatch record names a seat listed as `blocked` | UNCLASSIFIED | "seat <id> is live but blocked; whether it still owns this lane is written only in its `detail`, which is not a verdict" |
| 5 | `needs:`'s first token names the owner | A | the `needs:` line |
| 6 | `needs:`'s first token is `nobody` | B | the `needs:` line |
| 7 | `needs:`'s first token names any other party | E | the `needs:` line |
| 8 | status's first token is `blocked` or `parked` | E | the status line |
| 9 | the lane carries no `status:` line, or a status whose first token no reader of the ledger knows | UNCLASSIFIED | the defect itself |
| 10 | the lane names a decision id | UNCLASSIFIED | the ids, and which of them the decisions file carries at the read SHA |
| 11 | anything else | UNCLASSIFIED | "no `needs:` line, no dispatch record, no decided status — the A/B split is not derivable for this lane" |

Row 9 sits where it does deliberately. A live seat (rows 3 and 4) is a fact about the world and stands whatever the file says, but every row below row 9 reads the file's own fields, so a file whose status no reader can see must not be handed a confident class by one of them.

Row 10 was specified as class D — "it names a decision the repository has recorded" — and that was wrong, which the first review round caught at high severity. Membership of an identifier in a file at one commit proves only that the identifier is in the file. It is equally the shape of a lane citing a decision as background, a decision that answered one sub-question of it, a decision that said to defer, a decision since superseded, and a lane whose whole build is still ahead of it. The id is therefore printed so a human can follow it in one click, and the class stays unclassified. **Only `status: decided` makes a lane D**, because that value is written by somebody who read the answer. Measured on the one project's 106 open lanes, that correction moved 25 lanes out of D and left D empty, which is the true state of the ledger today.

Row 7's "any other party" was likewise a catch-all, and a catch-all in class E is the worst place for one, because E is the class nobody re-examines: a mistyped owner name would have become a confident external block. The external-party vocabulary is a closed set, and an unrecognised token is unclassified.

A merged pull request named in a lane is printed as a NOTE and never decides a class: a lane whose whole subject is "PR #175 is open and unmerged" names a pull request too, so merged-ness of a named number is not evidence that the lane is done.

A lane that declares a `done-check:` command has that fact printed, and the command is **never run**. A done-check is written to be run from the directory its lane was dispatched in and several of them fetch or build, so a board that ran every one would multiply those side effects by the size of the ledger. The board therefore has no effectful mode at all, and "read-only" is unqualified.

`git show origin/main:<decisions file>` reads the LOCAL remote-tracking ref, which is a snapshot that can be behind the remote. The board does not fetch, because fetching is a write to local git state and a board is not entitled to one; it prints the short SHA it read instead, so a stale snapshot is visible rather than silent.

## The five questions

**1. For each value the change decides on, which step fills it, and what share of live lanes carry it.**
The A-versus-B split is decided by the front-matter key `needs:`. It already exists and already carries the owner as its first token with a prose tail after it, in the same shape as `status:`. Measured 2026-11-30 over the 356 open lanes: **6 carry it, 1.7%**. That share is a finding, not a note — it means the board's own A/B half is empty for 98% of the ledger on the day it ships, and the writing rule is what fills it going forward. No other signal reaches the split: the broadest body marker (a heading naming a decision, a question or the owner) matches 102 of 356 where a hand census of one project found 10 of 104, so it would misreport an order of magnitude more lanes than it placed.
Class C is bounded above by the **28** dispatch records that exist beside 356 open lanes; no other lane can have a seat.
Class E by `status: blocked` reaches **1** lane, against 9 found by hand in one project, so that row is a floor and not the class.

**2. Restart, retry and a half-landed deploy.**
The board is a read-only derivation with no state of its own, so a second run is a second measurement and never a repair. It writes nothing, which is also why it cannot be half-applied. The writing rule is the half that writes, and it writes through the existing single writer, which rewrites a lane file through a temporary and renames it, so a reader never sees half a file.

**3. The largest real input.**
Measured 2026-11-30: 669 lane files, 28 dispatch records and 182 further control files in one directory, the largest lane being prose of several thousand words. The board reads each lane's front matter under the existing reader's bound and reads a lane's body only for decision ids, so its cost is linear in files. Measured 2026-11-30 on that corpus: **5.2 seconds** for all 696 files, including one seat listing and one `git show`. The 182 control files (`.flock`, `.watch.*`, `.alert.*`) are not lanes and are excluded by suffix, not by guessing.

**4. Every other reader of the same value.**
`status:` is read by `lane_status_is_closed` (the closed rule), by the startup lane listing, and by `handoff.sh --close`. A new `decided` value must be checked against all three before it is written anywhere, and it must NOT join the closed set: a decided lane is still open work, because somebody still has to build the answer. That is the whole reason the new value is needed instead of reusing `completed`.
The startup listing is the second consumer of the board's output: it already groups "Open, no session on it" and is capped, so it is fed the board's classes rather than a truncated flat list.

**5. The live values of the settings this depends on.**
`codex-cli 0.153.2`; no `~/.codex/*.config.toml` profile exists on this machine, so a tier is passed explicitly. The config repository's checkout auto-commits and auto-pushes tracked edits through a launchd watcher, so all work happens in a linked worktree and nothing is edited in the live checkout. The default branch is `main` at `8eb1241`.

## The `decided` status, reader by reader

`decided` means **the owner has answered, and the lane is still open because somebody has to build the answer**. The word ordinarily reads as finished, so the value is only half the contract: its prose tail must name where the answer is recorded, and the writing rule requires that. A `decided` line with no decision named is itself a defect.

It must be checked against every reader of `status:` before it is written anywhere, because a status one reader calls open and another calls closed makes a lane either reported twice or silently dropped, and no diff answers which:

| Reader | What must be true of `decided` | How it is checked |
|---|---|---|
| `lane_status_is_closed` | NOT closed. A decided lane is open work. | a test asserting the predicate returns non-zero for `decided` and for `decided — <prose tail>` |
| the startup lane listing | listed, and listed in its OWN group rather than folded into "nobody is on this" | a test over a fixture lane directory asserting the row appears with the word `decided` where the status prints |
| `handoff.sh --close` | a `decided` lane can still be closed, and closing it overwrites the value through the one writer | a test closing a `decided` fixture lane and reading its status back through the library's own reader |
| the board | class D, by row 2 | a case in the decision table's test |
| a human reading the file | the prose tail names the decision | the writing rule, plus the board printing the tail as its evidence |

The one writer, `lane_file_set_status`, needs no change: it replaces the first `status:` line of the front matter with whatever value it is given, and it already refuses a value spanning lines.

## The necessity gate

**What already does this?**
`hooks/lib/lane-status.sh` is the one reader of a lane's front matter and the one definition of closed. `hooks/inject-ops-lanes.sh` already renders the ledger into every session's opening context and already groups lanes by whether a session is on them. `handoff.sh --status` already reads live seats. `handoff.sh --close` already writes a lane's status, through that one writer.
Command run from the repository root: `grep -rl 'no session on it' .` → `inject-ops-lanes.sh`, `tests/inject-ops-lanes.test.sh`, and two memory bodies. Classified: the injector is EXTENDED (it becomes a consumer of the board's classes), the library is EXTENDED (the new status value is added there and nowhere else), the seat reading is REUSED by calling `--status` rather than parsing the seat registry a second way.

**Why can this not simply be the injector?**
The injector is a synchronous SessionStart hook: it must not stall a session, so it cannot read pull requests or the decisions file at a remote ref, and it cannot shell out to a seat listing. The board does exactly those things and is invoked by a human or a skill. The split is a lifecycle difference, not a preference.

**Does it contradict a recorded decision?**
The ledger's README says never to mass-rewrite statuses to reconcile a lane file with its record, and that a lane leaves the open set only by an explicit disposition. The board therefore only reports; it never edits a lane. The three spelling defects it finds (`resolved`, `state:` for `status:`, a missing status line) are printed as complaints for a human, not repaired.

**Can the constraint be enforced mechanically?**
Yes, and it is: a test asserts the board writes no file in the lanes directory, and a test asserts `decided` is not a member of the closed set.
