---
name: a-removal-census-needle-can-collide-with-a-foreign-identifier
description: A case-insensitive substring census proving a symbol is GONE will match an unrelated third-party identifier that shares a prefix — fix it in the predicate with a boundary rule, never with an exemption list and never by rewording the foreign name, and state the bound the narrowing gives up
metadata:
  type: feedback
scope: global
---

A removal proof is usually written as "zero occurrences of these symbols, case-insensitively, over
every tracked file". Case-insensitivity is usually right: it is what catches a live
`cap.dock.onAdjustWindow()` that a case-sensitive rule reads past, because the handler's spelling
differs from the symbol's. But a substring needle is a claim about CHARACTERS and the census is a
claim about a CONCEPT, and in any real tree those come apart on somebody else's identifier.

Measured 2026-11-23: a four-symbol census over 845 files went green on every file but one, and that
one was a comment naming `CDP Browser.setWindowBounds` — Chrome DevTools Protocol's own method, in a
spec explaining why it cannot background a browser tab. It shares eight characters with the removed
setter and nothing else.

**Fix it in the PREDICATE, by rule.** Require the symbol not to be followed immediately by another
identifier character. That is derived from what "names this symbol" means, so the file carries no
allowlist, and it keeps every real occurrence: a call `onAdjustWindow()`, a JSX prop
`adjustWindow={null}`, a quoted `` `setWindow` `` in prose, a path `Foo.adjust-window.test.tsx`. The
boundary is TRAILING ONLY, because a symbol reached through a longer identifier is exactly the hit
case-insensitivity exists for.

**Why not the other two remedies.** An exemption list naming the file is a hand-typed list with the
usual defect, and it exempts every future occurrence in that file too. Rewording the foreign API
name out of the comment is worse: a guard whose only route to green is editing a true statement
about a third party is the guard being wrong, and the next collision will be a different vendor's
name, so that fixes the instance and not the class.

**State the bound the narrowing gives up, in the file.** A tree that RENAMED the removed symbol to
`setWindowSomething` now passes, and nothing else covers that. A narrowing with no written bound
reads later as a loophole somebody slipped in.

**Two things to assert, because a census that stops matching goes quiet rather than red.** Exercise
the predicate on LITERALS in both directions — it must match each live shape and must not match the
foreign identifier — and assert the population is non-degenerate (a member count floor, named
members present), since the zero-occurrence assertion also passes for an empty population or a
predicate matching nothing. A census file that NAMES its own needles must exclude itself, derived
from `__filename` rather than written down; assert the exclusion took exactly one file, and expect
that assertion to FAIL while the file is still untracked, because `git ls-files` reads the INDEX.

A measured surprise worth expecting: the boundary rule does not double-count a symbol that is a
substring of a longer needle. `resetWindowToLesson` spells `setWindow` inside itself, but there the
inner match is followed by an identifier character, so only the longer symbol is reported.

Related: [[an-identifier-spelling-can-name-several-unrelated-concepts]] is the RENAME side of the
same fact, where the census is taken by the value's producer instead. [[a-mention-is-not-a-property]]
· [[a-guard-must-be-satisfiable-not-just-failable]] · [[a-denylist-only-holds-what-someone-typed]].
