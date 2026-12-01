---
name: a-remembered-vendor-pricing-formula-is-stale
description: "Never price a vendor's billed unit from a remembered formula — Claude's image cost is `ceil(w/28) x ceil(h/28)` visual tokens with per-tier long-edge and token caps, not the `(w x h)/750` of an older docs page; fetch the page, quote the rule beside the number, and say which half of a total is documented and which is estimated"
metadata:
  node_type: memory
  type: reference
  scope: global
---

A vendor's billing rule is a number-producing fact that changes without announcing itself, and a remembered version of it produces an answer that looks exactly as authoritative as a measured one.

**Why:** the formula is the whole cost estimate. A stale one can be close by luck at one input size and badly wrong at another, and nothing in the arithmetic says which case you are in.

**How to apply:** fetch the vendor's own page for the rule before computing anything, and write the rule into the report beside the number so the number can be re-checked without re-deriving it. State which parts of a total are the documented rule and which are an estimate, and say what share of the total each part is, so a reader knows how much the estimate can move the answer. Where the vendor offers a free exact counter (Claude's `/v1/messages/count_tokens`), prefer it; where no credential is available, say that the text half is estimated and name the ratio used.

Measured 2026-11-30 against `platform.claude.com/docs/en/build-with-claude/vision`: Claude processes an image in 28x28-pixel patches, so an image costs `ceil(width / 28) x ceil(height / 28)` visual tokens — not the `(width x height) / 750` that an older docs page gave and that I had remembered. Images beyond a tier's limits are downscaled first, and the tiers differ: Claude 4.7 and later allow a 2,576-pixel long edge and 4,784 visual tokens, every other model 1,568 and 1,568. Sixteen 480x774 contact sheets came to 7,992 visual tokens under the documented rule against 7,853 under the stale one — close here only because these images are small relative to both caps.

See also [[verify-claims-against-artifacts]] and [[a-setting-is-not-a-rate]].
