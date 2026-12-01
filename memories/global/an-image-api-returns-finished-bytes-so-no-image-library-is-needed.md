---
name: an-image-api-returns-finished-bytes-so-no-image-library-is-needed
description: A generation API returns encoded bytes in the format you ask for, so the feature needs no image library and the file size is a free request parameter — check that before designing around a dependency ban.
metadata:
  type: feedback
scope: global
---

A hosted image-generation API hands back FINISHED ENCODED BYTES in whatever format the request
names, so a feature that generates and serves images needs **no image library at all** — nothing in
your tree ever decodes, resizes or re-encodes. Establish that before you design around an image
dependency, because the dependency usually looks like the binding constraint and usually is not
one.

**Why this is worth a rule rather than a shrug.** The constraint presents as architectural and
expensive. Measured 2026-11-02: a repo whose whole-tree guard asserts ZERO `sharp` import edges,
whose serving process may not import Playwright, and which had already written a hand-rolled
pure-Node PNG encoder rather than take a dependency — all of which read as "producing an image here
is hard". It was not hard. The request named `output_format`, the response carried the bytes, and
the guard was never in the path. The design question that looked central ("how do we encode a PNG
without a library?") simply did not arise.

**The file size is a request parameter too, and it is FREE.** `output_compression` defaults to 100,
which is why a 1536x1024 photo came back at **1.27 MB** — an order of magnitude too big for a page,
and the number that makes people reach for a resizing library. Compression happens AFTER generation,
so lowering it costs **no extra tokens and therefore no extra money**: the same image at a lossy
setting lands near 120–180 KB. Check the request schema for a compression or quality knob before
concluding you need to post-process anything.

**Alex by token, not per image, and the counts do not transfer between model generations.** Ask the
provider's own `usage` block rather than any published per-image figure. Measured the same day:
`gpt-image-2` costs $0.041 at 1536x1024/medium while `gpt-image-2.5` costs $0.0106 — 3.9x cheaper at
IDENTICAL token rates, because 2.5 spends 343 output tokens where 2 spends about 1,056. Every
reseller's per-image number was wrong and they disagreed with each other. Price the configuration
you will actually buy, since one call cannot sweep size and quality — `[[verify-claims-against-artifacts]]`.

**The one thing a two-column price table cannot express** is that image INPUT is a THIRD rate
(measured: $5 text in, $8 image in, $30 image out). A text-to-image call reports zero image-input
tokens so the text rate is correct, but an image EDIT would underbook silently. Refuse the shape
rather than documenting the hazard — `[[encode-the-invariant-in-the-shape-not-another-guard]]`.

A generation call also has **no idempotency key**, so a retry buys a SECOND picture rather than
recovering the first. Dispatch exactly once, and book the worst case on any failure that might have
generated — the inverse of a chat path's retry policy, and the reason an image seam cannot just
reuse one — `[[budget-reservations-cover-call-multiplicity]]`.
