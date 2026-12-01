---
name: read-with-tab-ifs-collapses-an-empty-middle-field
description: "IFS=$'\\t' read -r a b c silently shifts every field after an EMPTY one, because tab is an IFS whitespace character and read collapses a run of those however IFS is set — read one field per line instead"
metadata:
  type: reference
scope: global
---

`IFS=$'\t' read -r state base head rest <<<"$tsv"` looks like a safe way to split one tab-separated record, and it is wrong whenever a field in the MIDDLE is empty.

Space, tab and newline are IFS *whitespace* characters in POSIX shells, and `read` collapses a run of IFS whitespace into a single delimiter no matter what IFS is set to.
Two adjacent tabs therefore act as one, every field after the empty one moves a place left, and the last variable comes out empty.
Setting IFS to a non-whitespace character such as `|` does not behave this way; setting it to a tab does.

**Read one field per line instead**, which preserves an empty field as an empty line: have the producer emit one value per line (`jq '[.a, .b, .c] | .[] | tostring'`), then read them in a brace group of `IFS= read -r a`, `IFS= read -r b`, … fed by a single here-document.
`tostring` keeps booleans and nulls from vanishing, and the empty `IFS=` stops leading or trailing whitespace being stripped from each value.
The bound this leaves open is a value that itself contains a newline, which is why it suits API fields (a login, a branch name, a status) and not free text.

**The failure hides behind a correct-looking refusal.**
Measured 2026-11-02 in a merge gate reading seven fields from `gh pr view`: an empty `headRefOid` made the script read the merge state as the branch name and the head owner as empty, so it refused the pull request for coming from another repository.
The five-field version before it had the identical collapse and looked right only because the shifted value, `CLEAN`, also failed the 40-hex commit-id test one line later — the right refusal for the wrong reason, which is why nothing caught it for as long as the field was never empty.
A test for this needs a payload whose MIDDLE field is empty; a payload missing the LAST field cannot see it.
