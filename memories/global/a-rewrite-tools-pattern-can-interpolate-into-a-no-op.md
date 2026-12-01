---
name: a-rewrite-tools-pattern-can-interpolate-into-a-no-op
description: "A mutant armed by `perl -pi` or `sed` whose PATTERN contains the subject's own `${...}` is read as a variable by the rewriting tool, so the substitution matches nothing, exits 0, and the green suite reads as SURVIVED — arm with a plain string replace that cannot interpolate, assert the occurrence count, and grep the file back before believing any verdict"
metadata:
  node_type: memory
  type: feedback
  scope: global
---

The language you are mutating and the language you are mutating it WITH both use `${...}`. `perl -0pi -e 's/.../.../'` interpolates its pattern before `\Q` has any effect, so a pattern quoting a template literal — `border: ${px(g.borderPx)} solid ${COLOR.rule}` — is read as a dereference of perl variables that do not exist. The substitution matches nothing. **Perl exits 0, the file is unchanged, and the suite is green.**

That green is MISARMED, and it is byte-identical to a SURVIVED: a real test weakness and a substitution that never happened produce the same exit code, the same counts and the same pass list. Measured 2026-11-29: one mutant reported 7 passed on an untouched file, and the only thing that distinguished it from a survival was grepping the source for the mutant's own text and reading an empty result. A sibling mutant in the same file worked, because its pattern escaped its `$` and `{` by hand — so "the tool works" was established by the arming that happened to be escapable.

**Arm with something that cannot interpolate.**

```
python3 -I - <<'PY'
from pathlib import Path
p = Path("<file>"); s = p.read_text()
needle = "<exact source text>"
assert s.count(needle) == 1, f"anchor appears {s.count(needle)} times"
p.write_text(s.replace(needle, "<mutated text>"))
PY
```

`str.replace` has no pattern language, the `assert` on the count refuses an anchor that is absent OR ambiguous, and the heredoc is quoted so the shell leaves `${...}` alone. **Then grep the file for the mutant's own text and read the result before running anything** — the arming is a claim until the file says otherwise, and prefer an anchor line that contains no `$` at all.

Revert by re-applying the one token and proving the file byte-identical by sha256 against the hash recorded BEFORE arming; `git checkout -- <file>` is not a revert, because it discards every uncommitted change in that file ([[a-git-checkout-restore-discards-the-change-under-test]]).

Related: [[a-mutant-must-arm-where-the-consumer-reads]] · [[a-substring-rewrite-can-redirect-a-mutant-to-the-original]] · [[a-mutants-rewrite-rule-can-prefix-match-its-own-subject]] · [[absence-needs-a-probe-that-could-see-presence]].
