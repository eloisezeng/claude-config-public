---
name: a-string-replacement-rewrites-the-text-you-splice
description: String.prototype.replace interprets $&, $-backtick, $' and $n INSIDE a string replacement, so splicing generated content through it truncates silently
metadata:
  type: feedback
scope: global
---

`String.prototype.replace`/`replaceAll` given a STRING replacement interprets `$&`, `` $` ``,
`$'`, `$$` and `$n` **inside the replacement** (ECMAScript's GetSubstitution), so splicing
content the call site did not author — a bundled script, a JSON fixture, a name that arrived
from a user or a document — silently REWRITES it. One `` $` `` pastes the whole of the text
before the marker in its own place; `$'` pastes the text after it.

**Why:** the hazard is a two-character sequence that no reviewer reads as special, and it is
produced by ordinary code: a regex built in a template literal (`` `^[A-Za-z0-9_-]{${n}}$` ``)
ends with exactly `` $` ``. Measured: one such occurrence inside a 500 KB esbuild bundle
truncated every page it was spliced into, the browser reported `SyntaxError: Unexpected end of
input`, nothing the harness installed arrived, and four e2e cases burned 30 s each timing out on
a readiness flag without reaching one assertion — on `main` as well as on the branch, for an
unknown number of runs. A production sibling spliced a feature's name into user-facing copy the
same way.

**How to apply:** splice by INDEX (`indexOf` plus two `slice`s), or pass a replacement FUNCTION,
which gets no such treatment. Put it in one named helper that FAILS CLOSED when the marker is
absent, doubled or empty — a mangled splice and a correct one look alike from outside, and so
does a marker that quietly stopped matching. Census the class by grepping every non-regex
`.replace(` whose second argument is not a literal, src and tests alike. Pin it with a POSITIVE
CONTROL asserting that `replace` really does eat those sequences on the same input; without the
control, "the text survived" passes for a helper with no property worth having, because almost
every input contains no `$` at all. When the symptom is a wait timing out, also fix the
REPORTER: a wait can only name what it waited for, so the page's own error must be carried out
or it is lost — see [[a-missing-check-may-fail-loudly-at-the-wrong-subject]] and
[[absence-needs-a-probe-that-could-see-presence]].
