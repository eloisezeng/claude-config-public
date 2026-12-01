---
name: a-tasks-files-line-names-where-behaviour-lives-not-what-you-may-write
description: A plan task's Files list names where the behaviour lives, and two of those paths may be unwritable — one generated, one owned by another party
metadata:
  type: feedback
scope: global
---

A plan task's `Files:` line is a pointer to where the behaviour lives, never a licence to write those paths.
Check each one against two questions BEFORE the first edit, because both failures are silent at authoring time and loud at gate time.

**Is the directory GENERATED?**
A guard that asserts set EQUALITY over a generated directory — `sorted(os.listdir(OUT_DIR)) == sorted(files)` — turns a hand-written file there into an immediate red on a required step, and the red accuses your new file rather than naming the generator.
The task is then a change to the GENERATOR plus a regeneration, and the generator's own naming usually differs from the plan's shorthand (`<call>.<word>.schema.json` for a line that said `deliver.schema.json`), so the plan's path is not even the file that will exist.
Expect a parity side too: one generator commonly feeds two languages and a `--parity` mode compares them.

**Does another party OWN it?**
Where a parallel split assigns one owner per contended file, a task's `Files:` line can name a file its own group does not own, and the owner rule's two remedies — read through the owner's exports, or move the task into the owner's group — can BOTH be unavailable, because a task in the other group waits on yours and moving it would make it wait on itself.
Resolve that in writing before editing: honour the rule where it bites, keep the forced edit to the minimum the compiler demands, name it in the brief, and require the integration merge to resolve that file as a UNION.
A contradiction inside one plan is a fact to adjudicate, not a reason to stop.

**Why:** a `Files:` line reads as an instruction and is actually a map. Measured 2026-11-29 in your-extension-project: one task's three paths were a file I owned, a file another group owned, and a generated schema whose directory a required selftest compares by set equality — so one of the three was unwritable and one was contended, and neither fact is visible from the task entry.

