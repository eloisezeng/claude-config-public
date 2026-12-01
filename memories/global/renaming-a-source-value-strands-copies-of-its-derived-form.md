---
name: renaming-a-source-value-strands-copies-of-its-derived-form
description: Renaming a constant other files DERIVE from gets no census from grepping the constant's own spelling — every hand-typed copy of the DERIVED form (a registrable domain taken from a URL, a storage key built from an id, a slug cut from a title) is a separate literal the search never sees; grep the derived form too, classify each hit coupled vs self-consistent, derive the coupled ones at the call site, and expect only the suite that exercises the real consumer to see the breakage
metadata:
  type: feedback
scope: global
---

Renaming a value that other files consume is two searches, and the obvious one finds the smaller half.
Grepping the constant's own spelling finds every file that IMPORTS it, which is the typed edge and is already safe.
What the rename actually breaks is every file that typed, by hand, a copy of something DERIVED from that value — the registrable domain of a fixture's URL, a storage key assembled from an identifier, a slug cut from a title, a path built from a name.
Each of those is its own literal with its own spelling, and no search for the original ever returns it.

Measure both: grep the source spelling AND the derived spelling, then classify every hit of the second, because they are not one class.
A hit is COUPLED when the code under test reads the derived value from the renamed source, so the copy must now agree with it.
A hit is SELF-CONSISTENT when the file writes and reads that string entirely within itself and never consults the source, in which case the rename cannot touch it.
Derive the coupled ones from the source at the call site rather than retyping the new value, which only moves the defect.
Deriving the self-consistent ones as well is usually right anyway: one spelling carrying two meanings in one file is what makes the coupled failures unreadable.

Expect the failures to look unrelated and to be invisible to the cheap suite.
A key that no longer matches does not throw; it selects a DIFFERENT record, so a reader returns the defaults instead of the seeded value, and the test fails on a wrong boolean rather than on a missing site.
Another reader gets `null` and throws on a property of it, which accuses the property.
A unit suite that stubs the store cannot see any of it: the breakage needs the real consumer — a real browser, a real storage backend, the real record — so a green unit run at a four-defect commit is the expected reading, not a surprise.

Fix the prose in the same change.
Comments that state what the renamed fixture declares are claims about the old value, and nothing typechecks a sentence.
