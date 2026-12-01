---
name: a-guard-that-re-reads-source-as-code-is-lexing
description: A guard matching source text is a lexer; when its region yields a finding every round with severity rising, replace the mechanism with the compiler's parser rather than patching another pattern
metadata:
  type: feedback
scope: global
---

A guard that asks what a source file DOES — which files hold a client, which call a sending API, which import a built-in — is re-reading the source as CODE, and that is LEXING.
Written in regular expressions it needs a comment stripper, a string blanker, an escape decoder and a quote matcher, and each one is a pass over the whole file that runs before the others know where anything begins.
Every such pass is a hole, and the holes are found one per review round.

Read a RISING severity in one region as a verdict on the DESIGN, not as another missing case.
Measured 2026-11-28 on `shared/node/guards.ts` in `your-org/your-extension-project`: one medium in round 1 (the name admitted an escaped identifier), one medium in round 2 (escapes were decoded before the strings were lexed, so one `"\x22"` became two quotes and moved every boundary after it), and TWO highs in round 3 — a template-quoted dynamic import that the two-quote pattern could not see, and a comment stripper that corrupted `"a//b"` so a real `fetch("/x")` on the next line reported nothing.
Three rounds, four patches, four more holes.

**Why:** the compiler's own front end removes the class instead of relocating it.
`ts.createSourceFile` has nothing to strip, because comments are trivia and never nodes; nothing to decode, because `.text` on an identifier or a literal is the cooked value the engine sees; no quote boundary to find, because the parser found them; and no regular-expression-literal-versus-division ambiguity, which is the case a tokenizer written by hand gets wrong (`/it's/` opens a string that never closes).
The rewrite's own answers on the real tree were identical, finding for finding, so the cost was zero and the four holes closed at once.

**How to apply:** when a guard region produces a finding in consecutive rounds with the severity rising, stop patching and name the mechanism as the finding.
Reach for the project's own compiler, even at the price of a development-only dependency: `typescript` resolves from the directory of the IMPORTING file upward, so a guard under `shared/node/` cannot see a sibling package's copy and needs the dependency declared where it lives.
Make it FAIL CLOSED — a file the parser cannot read is reported under its own rule and still scanned for what its partial tree shows, because a guard answering "no findings" for a file it could not read is fail-open and the shape of that failure is silence.
Pin an internal read exactly: the fail-closed answer needs `SourceFile.parseDiagnostics`, which is not on the public type, so the version is pinned exactly, the guard THROWS when the channel is absent rather than answering "no errors", and one row is the positive control.
Expect the rewrite to redden a row that asserted a hit on source no engine runs: ours demanded a send from `new globalThis?.WebSocket(…)`, which is a syntax error (`node --check` exits 1 at the `?.`), so the row was SPLIT with the measurement rather than weakened.

Related: `[[a-guards-two-halves-may-read-the-lexed-and-the-raw-source]]` is the same file's other asymmetry, and `[[a-mention-is-not-a-property]]` is the shape a text-matching guard takes when it passes on the half-done fix it exists to catch.
