---
name: an-in-place-rewrite-needs-its-line-count-read-back
description: an anchored in-place splice deletes or duplicates whatever lies between its two anchors, and neither the tests nor the typecheck can see it, so assert the removed-line count against version control
metadata:
  type: feedback
  scope: global
---

A "rewrite this block in place" edit is a DELETE plus an INSERT, and the delete is the half nothing
reports. Three faces, all measured:

- **A span taken to end-of-file.** `s[s.index(marker):]` succeeds, exits 0, prints nothing, and
  removes every section after the one being rewritten (measured: 3,685 lines to 449).
- **An end anchor that LOOKS bounded and is not.** `src.rindex("});")` reads as "the end of this
  block" and resolves to the LAST such token in the file, so a splice ending there deleted the 160
  lines after the insertion point — two `describe` blocks and seven tests — in a source file.
- **A start anchor that resolves EARLIER than assumed.** `src.index("## Lane")` was spliced as
  though that heading followed the section being replaced; it preceded it, so the result DUPLICATED
  forty lines instead of truncating them.

**Why:** the edit's own success is not evidence about its SCOPE. A `.replace(old, new)` whose `old`
was computed from an index cannot fail, and a `tail` of the result looks right either way because
the new text is the last thing written. On a SOURCE file the loss is invisible to the suite and the
compiler — every surviving test still passes and `tsc` is clean, since a deleted test cannot fail;
the only signal in one real case was two now-unused imports flagged by eslint, minutes later, at
push time.

**How to apply:** prefer a `.replace(exact_old_text, new_text)` with an `assert count == 1`, which
cannot run past its own text. Where a span is unavoidable, bound it at the NEXT marker, never at
end-of-file and never at a token that recurs. Then measure the scope rather than the colour: for a
tracked file, `git diff <base> -- <path>` must show ZERO removed lines, and for a test file the
`describe`/`it` census must differ only by the names added; for an untracked one, `wc -l` read back
against the pre-edit count in the same turn. Repair by rebuilding from `git show <base>:<path>` plus
the block rather than by patching the damage. Before the first such edit, ask whether the artifact
has any copy at all: an untracked file in a tree nobody commits from has no history, no diff and no
restore, so a load-bearing read surface belongs in version control or gets copied aside first. See
[[a-handoff-doc-must-not-assert-a-drop-it-has-not-made]] for the related rule about what a brief may
claim, and [[verify-claims-against-artifacts]] for the general form: verify against the artifact the
step should have produced, which here is the file's own extent.
