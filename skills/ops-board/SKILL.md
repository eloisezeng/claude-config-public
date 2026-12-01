---
name: ops-board
description: Answer "what is open", "what is done", "what still needs me" or "what can run in parallel" about the operational lane ledger by DERIVING each item's state from sources that move, rather than by reading what the ledger says about itself. Use this whenever the user asks what is outstanding, what is waiting on her, what is already finished, what a session could start right now, or how much of a repo's backlog is really still open — and before any report, status summary or Artifact page that quotes a count of open work.
---

# The derived ops board

## The question this exists for

`~/.claude/ops/lanes/` records open work, and `status: open` covers four different states that need four different answers.
An item waiting on the user, an item nobody has started, an item a live seat is already building, and an item whose work landed on `main` weeks ago all read identically.
So a report built from the ledger's own words tells her that questions she has already answered are still hers.

**Measured 2026-11-30: a status report named three answered questions as still open, because all three answers were filed in a repository's decisions document and none of the three items had been touched.**
Separating the four states by hand, for 104 items of one repository, took a subagent 11.6 minutes and roughly 348,000 tokens.

`bin/ops-board` does it mechanically in seconds, with no model call, and it says UNCLASSIFIED wherever no signal decides — it never guesses what a body's prose means.

## Running it

    ~/.claude/bin/ops-board --repo <absolute path to the repository>

Add `--json` for the machine-readable form when you are going to compute on the answer rather than read it.
Other arguments worth knowing: `--ops` (the ledger, default `~/.claude/ops`), `--ref` (the ref the decisions file is read at, default `origin/main`), `--decisions` (default `docs/design-decisions.md`), `--no-seats` (skip the live-seat reading when it is slow or unavailable), and `--owner-token`.

**Pass the owner token from the environment, never as a literal:** the script and this skill are published through a public mirror, so her name is deliberately in neither.
It defaults to `$OPS_BOARD_OWNER`, so an exported value needs no flag at all.

## Reading the answer back to her

Give her the four actionable lists, in this order, in plain words — not the class letters, which mean nothing to her:

1. **Waiting on you** — she has to answer something before anybody can build it. This list goes first and every item names the question.
2. **Ready to build, nobody on it** — the answer exists and the work has not started. This is the parallel-work list: when she asks what can run at once, this is the answer.
3. **Being built right now** — a live seat owns it. Name the seat by its job id so she can open it.
4. **Finished or obsolete** — landed, merged, or no longer a question. Say what the evidence was.

Then say plainly how many items the board could NOT classify, and why.
That number is usually the largest one, and it is honest information rather than a shortfall: it counts items whose state exists only in a human's prose.
**Do not paper over it, and do not guess at it.** An item the board prints as UNCLASSIFIED is an item whose owner nobody recorded.

Every count you hand her names its source in the same sentence, as all numbers do: "66 ready to build, counted from the board's run just now", never a bare "66".

## Offering the page

After the lists, offer a Claude Artifact page — four columns, one card per item, the question or the next action on each card.
Publish it with the `Artifact` tool; never open Lavish.
A board is the shape of thing she reads repeatedly, so offer to pin it once.

## What the board will not do, and why that is the design

- **It never edits a lane.** The ledger's own README forbids mass-rewriting statuses to reconcile an item's file against its dispatch record, because a disposed record beside an open file is two different facts and no count can tell them apart. The board reports; a human disposes.
- **It never reads a seat's `detail` as a verdict.** That field is prose a seat wrote about itself, and a seat blocked on a question keeps saying it needs her long after the question was answered. Ownership comes from the seat being LIVE, not from what it says.
- **A named decision id is a MENTION, not a disposition.** An identifier an item names and a decisions document carries proves only that the string is in the document — it reads identically for an item citing a decision as background, a decision that answered one sub-question, a decision to defer, a superseded decision, an unrelated id a scanner matched, and an item whose whole build is still ahead of it. The board prints the id as a note to follow in one click and takes the verdict only from a status somebody wrote after reading the answer.

## When the board's actionable half comes back empty

That is a finding about the ledger, not a failure of the script, and it is worth saying so.
The A-and-B split is read off a front-matter `needs:` key and the `decided` status, and on 2026-11-30 those carried only 1.7% of open items — so almost everything printed UNCLASSIFIED.
The rule that raises it over time is the writing rule in `CLAUDE.md`: a session that records one of her decisions sets that item's own `status: decided — <where the answer is>` in the same change.
If you are running this board and the lists are thin, the useful thing to tell her is which signal is absent, and that each decision recorded from now on fills it in.

## Related

- `bin/ops-board` — the script. `docs/ops-board-spec.md` — its decision table, its five measured questions, and the reader-by-reader contract for the `decided` status.
- `hooks/lib/lane-status.sh` — the one definition of closed, and of `decided`. The board imports its rule rather than restating it.
- `inject-ops-lanes.sh` — the startup listing, which shows the same groups cheaply and synchronously; the board is the version that may read remote refs, pull requests and live seats because a human invoked it.
- `repo-housekeeping` — stray dispatch clutter, which is a different question about the same directories.
