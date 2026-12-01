---
name: a-comment-in-your-own-voice-cannot-go-inside-a-template-literal
description: Explanatory prose written in a codebase's own voice cites names in backticks, and one backtick inside a template literal ends the template, so the parse error lands on a line the comment did not touch
metadata:
  type: feedback
scope: global
---

A comment written in a codebase's own voice puts backticks around every name it cites.
A template literal ends at its first unescaped backtick.
Putting the first inside the second is therefore a PARSE error rather than a style point, and the error does not land where the comment is: the compiler reads the rest of the template as code, so it reports something like `TS1351: An identifier or keyword cannot immediately follow a numeric literal` on whatever line of the embedded language happens to contain a digit.

Measured 2026-11-30 in `extension/src/page/offer.ts`: a four-line `/* ... */` explaining one CSS rule, written inside the stylesheet's template literal and citing `` `.zpop` `` and `` `font-size:14px` ``, produced three errors at a `padding` line further down and none at the comment.

The remedy is a placement rule, not an escaping one.
Every explanation of a rule inside an embedded language (CSS-in-JS, SQL, an HTML builder, a shell script built by string) goes in the enclosing function's docblock, where prose is prose.
Write that rule down beside the template the first time it bites, because the next person will reach for the same comment in the same place and read the same misdirected error.

The sibling trap is that a comment INSIDE the template also ships: it is emitted into the stylesheet or the query the consumer receives, so even when it parses it is payload rather than source.

Related: [[a-mutants-literal-is-quoted-by-the-comment-beside-it]], [[enumerate-the-transforms-between-authoring-and-use]].
