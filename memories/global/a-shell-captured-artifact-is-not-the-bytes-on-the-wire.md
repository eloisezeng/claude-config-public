---
name: a-shell-captured-artifact-is-not-the-bytes-on-the-wire
description: Hashing or sizing a downloaded artifact through a shell variable disagrees with the file for reasons that have nothing to do with the subject, and the false alarm arrives exactly when you are gating a deploy
metadata:
  type: feedback
  scope: global
---

`$(curl …)` strips every trailing newline, and `${#var}` counts CHARACTERS, not bytes.
So a comparison written as

```sh
LIVE=$(curl -sL "$URL")
printf '%s' "$LIVE" | shasum -a 256          # a different digest from the file's
echo "${#LIVE}"                              # a smaller number than wc -c, on any UTF-8 page
```

disagrees with `git show <ref>:<path> | shasum -a 256` on an artifact that is byte-identical.
Measured: a live page read as 17,823 against the repository's 17,879 with a wholly different
sha256, and `diff` of the two SAVED FILES printed nothing — the page had em dashes, and the
command substitution had eaten the final newline.

The cost is not the arithmetic, it is WHEN it lands.
This comparison is the gate "the live artifact already matches `origin/main`" that runs
immediately before merging into an auto-deploying branch, so its false mismatch looks exactly
like the dangerous finding it exists to catch — a deploy path that silently stopped running —
and the obvious next move is to hold the merge and hunt a drift that is not there.

Download to a FILE and compare files: `curl -sL "$URL" > live.html`, write the reference out with
`git show <ref>:<path> > ref.html`, then `shasum -a 256 live.html ref.html` and `wc -c` on both.
`diff -u ref.html live.html` printing nothing is the reading that settles it, and the digests then
agree.
Keep the downloaded copy as the artifact the claim rests on rather than re-fetching to re-check,
since the subject can move between two fetches.
