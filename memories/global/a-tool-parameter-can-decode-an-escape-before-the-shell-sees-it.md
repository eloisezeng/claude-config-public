---
name: a-tool-parameter-can-decode-an-escape-before-the-shell-sees-it
description: The Bash tool's own parameter decodes \uXXXX, so a quoted heredoc lands a real character on disk and a later patch spelling the escape matches nothing
metadata:
  type: reference
scope: global
---

A quoted heredoc (`<<'EOF'`) passes its bytes to the file unchanged, so it reads as the safe way to author an edit script whose needles must match existing source bytes.
That is a claim about the SHELL, and the decoding happens one layer earlier: the Bash tool's `command` parameter itself turns `\uXXXX` into the character before any shell runs.
Measured 2026-11-23: a script authored through `<<'PYEOF'` containing `"—"` landed on disk holding a real em-dash, and a second patch script whose needle spelled `\\u2014` found ZERO matches in it.

The failure does not look like a transform. It looks like a wrong anchor, because the needle is visibly identical to what you typed.

So: when a patch must match a line you authored through a tool parameter, anchor it on a PLAIN-ASCII substring of that line, never on the escape — and read any `count == 0` on a needle you just wrote as a question about what reached disk, not about the file.
`od -c` or `cat -v` on the line settles it in one command.

This is the same class as `[[enumerate-the-transforms-between-authoring-and-use]]`: the artifact that ACTS is not the one you authored, and the transform here sits in the tool, not in the shell you chose to avoid it.
Distinct from `[[echo-fabricates-structure-in-zsh]]`, which is zsh's builtin `echo` interpreting backslashes inside the shell.
