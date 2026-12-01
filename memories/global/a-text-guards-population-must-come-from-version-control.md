---
name: a-text-guards-population-must-come-from-version-control
description: "A guard scanning the tree for a forbidden phrase must take its file set from `git ls-files`, never a walk — a walk reads the test runner's own cache, whose stored node ids carry the guard's parametrisation labels and therefore the forbidden phrase verbatim; and the guard catches its own source, because it must quote the phrase as its own control"
metadata:
  node_type: memory
  type: reference
  scope: global
---

A guard that asserts some phrase appears **nowhere** in the tree has two self-reference problems, and a directory walk hits both. Neither is visible by reading the guard; both appear on its first run, as hits that look exactly like real findings.

**The runner's cache is a writer.** `pytest` stores node ids in `.pytest_cache/v/cache/nodeids` and `lastfailed`. A parametrised guard's ids ARE its parameters, so a guard whose cases are the forbidden phrases writes those phrases into the cache, which the next walk then reads back as a violation. Measured 2026-11-21 on a docs-claim guard: its first run reported `analyzer/.pytest_cache/v/cache/nodeids` and `lastfailed`. A walk also reaches `node_modules`, build output and sibling worktrees, and a sibling worktree is another branch's files reported as this branch's (`[[a-build-dir-in-the-tree-reddens-whole-tree-guards]]`).

**The guard catches itself.** It has to spell each forbidden phrase at least twice — once as the pattern, once as the synthetic positive control that proves the pattern is not a typo matching nothing. Exclude the guard's own path, but DERIVE it from `__file__` (`Path(__file__).resolve().relative_to(REPO_ROOT).as_posix()`) rather than hand-naming it, so a rename cannot silently reopen the hole, and make the control tests assert the pattern matches those very occurrences — otherwise the exclusion is unchecked text.

**How to apply.** Take the population from `subprocess.run(["git","ls-files","-z", <pathspec>])`, and `pytest.fail` when git is absent or refuses: the assertion is an ABSENCE, and an empty scan satisfies every absence, so the fallback a walk offers is precisely the fail-open to refuse (`[[a-guard-must-be-satisfiable-not-just-failable]]`, `[[absence-needs-a-probe-that-could-see-presence]]`). Version control is also the only definition of "a file somebody authored here" that a generated artifact cannot join. Keep a population floor (`len(scanned) >= N`) and name the specific files the defect lived in, so a pathspec that stops matching reddens instead of passing. Prove the rule and the sweep are ONE by running the finished guard against the UNFIXED tree — `git archive <base> | tar -x` into a scratch directory, re-`git init` it so `git ls-files` resolves there, and require the hit count to EQUAL what the sweep rewrote (measured: 17 and 17). The switch is also far cheaper: that guard's scan went from **19.05 s to 1.06 s**.
