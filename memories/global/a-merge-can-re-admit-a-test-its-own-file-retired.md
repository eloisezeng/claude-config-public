---
name: a-merge-can-re-admit-a-test-its-own-file-retired
description: A file that RECORDS its own retirements in a header carries a checkable claim nothing checks — taking the other side's copy of that file keeps the note and brings the retired body back with it, so the note documents its own violation and reads as satisfied; after merging any file your branch removed content from, re-check every absence its own note asserts
metadata:
  type: reference
  scope: global
---

A branch that retires a test well writes WHY in the file's header: the test's title, the requirement rows that retire it, and where the replacement coverage lives. That header is the best practice and it is also the trap. A later merge from the other side resolves the file by taking THEIR copy — which never had the deletion — and the result keeps your header while restoring the body it says was removed. The file now asserts an absence that is false three screens below, and no guard reads prose, so nothing fails at merge time.

The red arrives later and points at the wrong thing. The re-admitted test reaches its subject through the surface your branch deleted, so it does not fail on an assertion; it TIMES OUT on a locator for an element that no longer exists, in a suite step that also carries unrelated inherited failures. Read as a product defect, it sends the next reader to debug a renderer that is intact.

**Measured 2026-11-30.** A fan-out seat's integration merge took `origin/main`'s copy of `extension/test/e2e/settings.spec.ts`. The header, surviving from the branch, read "WHAT G2-12 RETIRED IN THIS FILE" and named, in full, the case "R-094 to R-106, R-211: the install dialog in the real panel" together with the rows that retired it (`R-065 to R-071 | retired | The chat thread, its replies, and its idle state are set aside`, and `R-094 | retained with changes | The Template account of section 56 replaces the install dialog`). The case itself was present below, and it timed out after 30 s on `locator('[data-part=template]')`. At the branch tip before the merge that file held ONE test; the case was main's.

**The three measurements that separate "my branch broke it" from "the merge re-admitted it", in the order that settles it fastest.**

1. Run the failing file at the OTHER side's commit, with its build actually run first. A scratch worktree missing `dist/` measures a missing build and nothing else — that attempt reported failures in cases that are green everywhere, which is the tell.
2. Ask whether the case existed on YOUR side: `git show <your-tip-before-the-merge>:<file> | grep -c '^test('`. One test against the merged file's four named the import direction immediately.
3. Ask what still CALLS the surface. `grep -rn <opener> src test` naming only the opener's own definition — zero callers — proves the route is gone, and `grep -c '<the element>' dist/<bundle>` reading 0 after a fresh build proves the test could only ever time out.

**The disposition is the disposition table's, never the test's colour.** Removing a test is weakening coverage unless the project's own record says the surface is retired AND the replacement is real. Quote the rows, then COUNT the replacement rather than quoting the header's claim about it: here `panel-account.spec.ts` was opened and found to hold 8 cases, one of them the retained requirement's own substance. Then remove the case a second time, take its now-unused imports with it, and add one sentence to the header saying the merge re-admitted it, because the next merge from that side will do it again.

The general form, which costs one command: after merging any file your branch DELETED content from, re-read that file's own notes and check each absence they assert is still an absence. The claim is written down and machine-checkable; it is simply that nobody reads it.
