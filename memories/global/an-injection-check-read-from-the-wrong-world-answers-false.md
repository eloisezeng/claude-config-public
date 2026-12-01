---
name: an-injection-check-read-from-the-wrong-world-answers-false
description: A browser extension's content script claims its flag on its own isolated world, so a page-world read of that flag answers false however well the injection worked
metadata:
  type: feedback
scope: global
---

A browser extension's content script runs in an ISOLATED JavaScript world that shares the DOM
with the page and shares nothing else, so a flag the script sets on `globalThis` is invisible to
the page's own world. A Playwright `page.evaluate(() => "__flag" in globalThis)` therefore answers
`false` for a perfectly successful injection, and the test reads as a product defect.

Ask the flag through the same world the writer used: `chrome.scripting.executeScript({ target,
func })` runs in the isolated world, so its `result` sees what the content script wrote. Evaluate
it from the service worker (`worker.evaluate`), which is the context that holds `chrome.scripting`.

**Why:** the two worlds are the same page and the same DOM, so nothing about the probe looks
wrong — the only tell is that the answer is false in both directions, and a negative control
therefore passes for the wrong reason. The DOM is shared, so an assertion on ELEMENTS your-extension-project placed
is readable from either world and is the assertion to prefer; a `globalThis` flag is not.

**How to apply:** when a browser test asserts that an injected script is or is not present, name
the WORLD each side of the assertion runs in before trusting a red. Read any observed `false`,
`undefined` or empty value as a claim about the execution context first, the same way
`[[a-test-environments-parser-deletes-the-property-you-assert]]` reads an empty computed style as
a claim about jsdom. Separating the test defect from the product defect takes ONE instrumented run
that prints from inside the production code — see
`[[a-new-detectors-first-run-measures-the-detector]]`.
