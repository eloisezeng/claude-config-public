---
name: an-estimate-is-admissible-when-its-bound-cannot-move-the-decision
description: When a requirement asks for a figure in a unit the artifact cannot give, measure the unit it can give, derive the rest by a stated rule, then bound the estimate and show the bound cannot move the decision the figure informs
metadata:
  type: feedback
scope: global
---

A requirement asking for a figure can name a UNIT the artifact cannot give, and the two obvious moves are both wrong: reporting the estimate bare invites the reader to treat it as a measurement, and refusing it outright leaves the requirement unanswerable for ever.

Do three things instead.
Measure exactly in the unit the artifact CAN give.
Derive the other unit by a rule you write down, labelled an estimate.
Then BOUND the estimate's error and compute the decision the figure informs at both ends — if the decision is the same at the estimate and at the pessimistic bound, the DECISION is measured even though the figure is estimated, and you say exactly that in the sentence the reader sees.

**Why:** the reader's question is never the number, it is the decision the number settles, and a bound that cannot move that decision retires the estimate's uncertainty completely. If the two ends disagree, the estimate is not good enough and you need the real instrument, which is also worth knowing before you ship a figure.

**How to apply:** name the unmeasurable unit and why the artifact cannot give it (a masked capture holds no text, so no tokenizer can run and a count-tokens endpoint has nothing to count); measure the obtainable unit exactly; state the conversion; recompute at the pessimistic bound; and report which half is measured and which is estimated in the same sentence, never in a footnote.

Measured on 2026-11-30 pricing one real menu for your-extension-project's R-553: the page capture carried per-element character counts and no page text, so the token count was unobtainable while the price was per token. Characters came to 21,333 exactly; the token estimate at four characters per token was 5,334; the pessimistic bound of one token per ASCII character was 21,333, still 4.7x below the model's 100,000-token price-band boundary. The BAND was therefore a measurement, and the price was under one cent at both ends ($0.0018 and $0.0073) against a model forty times dearer — so every decision the figure informs survived the estimate's whole error range.

Related: [[a-setting-is-not-a-rate]] · [[verify-claims-against-artifacts]] · [[counting-a-set-is-not-classifying-it]]
