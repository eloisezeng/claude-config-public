---
name: a-guard-that-predicts-a-writer-must-be-that-writer-run-dry
description: A predicate that answers "will the writer accept this input?" must BE the writer run as a dry run — one program, verdict in one place — because two implementations of "the same rule" drift in BOTH directions and each side's own tests read green
scope: global
metadata:
  type: feedback
---

When a caller has to choose which file, row or record to write, it asks a predicate first: *would the writer accept this one?*
**Write that predicate as a DRY RUN of the writer's own program — the same text, the verdict computed in one place — never as a second implementation of the same rule.**
Two programs that "apply the same rule" are two rules, and nothing in either side's tests can see them disagree.

**Measured 2026-11-17, `hooks/lib/lane-status.sh` in claude-config.**
A predicate (`lane_file_is_lane_file`) and a writer (`lane_file_set_status`) were written as two awk programs over the same front matter, one day apart, and they already disagreed in both directions on three shapes:

| input | predicate | writer | the loss |
| --- | --- | --- | --- |
| `---\nstatus: open\nlane: x\n---` | accept | REFUSE | the writer stopped reading fields at the first `status:` and never saw `lane:` below it, so a lane dispatched from such a file could never be closed, at any number of re-runs |
| closing `---` past byte 65,536 | REFUSE | accept | the predicate had a private `head -c 65536` window; the caller skipped the file in silence and removed its dispatch link, leaving it listed as open work |
| `---\nlane: x\nstatus: open` (unterminated) | REFUSE | accept | here the WRITER was right: the listing's reader reads that file's fields, so refusing to write it leaves it open in front of every session |

The repair was one `_LANE_FM_AWK` string run by both — the writer for real, the predicate with printing suppressed and an early exit at the closing delimiter, both exiting through one `END` block.
All eleven shapes then agreed, and the three above are now rows in the suite.

**Pin it with a per-shape table asserting the two answers EQUAL, plus the value the consumer's own reader gives back.**
Parity alone is satisfied by two functions that both do nothing, and the suite only found the duplicate-field defect below because the table also read the status back.

**Unifying the predicate with the writer does not unify either with the READER, so census the reader's acceptance set too.**
Measured 2026-11-19: the reader listed a file opening straight into `lane:` / `status:` lines, with no `---` fence, as open work, while the one writer (and so the predicate) refused it, and the suite had that shape pinned as REFUSED — 10 of 226 lane files, 6 open, each close recording "done" and leaving the file saying open.
Widen the writer to every shape the reader accepts, flip the pinned row, and run the dry predicate over the real store, at the listing, so a shape the two still disagree on is named before a close needs it.

Two siblings of the same class, both measured in the same arc:

- **A field that may appear twice has a first and a last, and the two sides pick differently.**
  The writer replaced the FIRST `status:` line of a front matter while the reader took the LAST, so a correct write was invisible: after writing `completed` the listing read `second`.
  Decide which occurrence is authoritative and make the writer leave exactly ONE.
- **A store whose reader cannot tell an ABSENT key from an EMPTY value cannot carry a three-state fact in two keys.**
  `sed -n 's/^k=//p' | tail -1` prints nothing and succeeds for both, so a "the key is present" branch is unreachable and the fallback arm silently never fires — here that would have refused every record written before the field existed, which was the defect being repaired, re-entered from the other side.
  TAG the value instead (`lane:<v>` for a value that may itself be empty, the word `none` for the other fact, absent for an old record) and give the unparseable shape its own fail-CLOSED reading.

Related: [[a-mention-is-not-a-property]] · [[a-guard-must-be-satisfiable-not-just-failable]] · [[a-gate-may-not-read-its-verdict-from-the-gated-party]]
