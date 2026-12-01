---
name: a-merge-retires-the-other-sides-tests-so-attribute-the-count-per-file
description: A merge can make your suite SMALLER, because the other side deleted tests while you worked, so a test count that falls across a merge is not evidence of a loss until every missing test is attributed to a side, per file and by title
scope: global
metadata:
  type: feedback
---

A suite's test count falling is the shape of a real defect — a lost worker, a file that never ran, a glob that stopped matching a directory — so a merge that takes the count down reads as one of those.
It usually is not.
The other side of the merge has been deleting tests too, and a clean auto-merge of a file your branch never touched takes those deletions silently: there is no conflict marker, no diff line in your own change, and nothing in the merge commit's message about it.

The reading that settles it is per FILE and then per TITLE, and it is cheap because it needs no run:

    for rev in <pre-merge-head> <merge>; do
      for f in $(git ls-tree -r --name-only $rev <test-dir> | grep '\.spec\.ts$'); do
        echo "$(git show $rev:$f | grep -cE '^\s*(test|it)\(') $f"
      done | sort -k2
    done

One file accounting for the whole delta is the ordinary answer, and the next question is whose deletion it was: `git diff --stat <merge-base> origin/main -- <test-dir>` names the other side's own edits to that file.
Then diff the TITLES, not the counts, because a count delta of five can be six deletions and one addition, and the titles say what was retired.
Each retired title should name something the other side deliberately removed; a title naming YOUR feature is the real finding.

Measured 2026-11-30: a branch's end-to-end suite went 273 passing before a merge to 268 after it, and all five were one file, `blocks.spec.ts`, cut from 21 test declarations to 16 by the other side's pull request when it retired a pill and its popover — six titles gone, every one naming that popover or pill, and one narrowed from `R-124, R-126` to `R-124` because the second rule was the popover's own.
The branch had never touched that file, so git took the deletions with no conflict, and every other spec file's count was identical across the two heads.

The general rule is that a count is a signal and never a verdict: a count differing across a merge is a question about WHICH members moved, and only the member-by-member answer can tell a retirement from a loss — `[[counting-a-set-is-not-classifying-it]]`, `[[a-merge-can-re-admit-a-test-its-own-file-retired]]`, `[[merge-clean-is-not-merge-correct]]`.
