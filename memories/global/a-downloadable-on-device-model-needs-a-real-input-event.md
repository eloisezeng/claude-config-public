---
name: a-downloadable-on-device-model-needs-a-real-input-event
description: Chrome's Prompt API reports "downloadable" in a fresh profile and create() then needs a user activation; a DevTools-protocol mouse click supplies it, headless, with no person present
metadata:
  type: reference
  scope: global
---

In a fresh Chrome profile `LanguageModel.availability()` answers `"downloadable"`, and `LanguageModel.create()` will only start the download from inside a user activation.
An unattended measurement can supply one: put a button on an extension page and send `Input.dispatchMouseEvent` (`mousePressed` then `mouseReleased`) over the DevTools protocol; the click handler's `create({ monitor })` then reports `downloadprogress` as a fraction from 0 to 1.
This worked in headless Chrome 158 (`--headless=new`) with no GPU flag, launched directly rather than through Playwright, whose `--disable-component-update` default blocks the download, and with the extension loaded by `Extensions.loadUnpacked` because `--load-extension` is inert — see [[a-command-line-loaded-extension-may-never-load]].
Measured 2026-11-28: the download took 1,264 s and left 4.29 GB under `<profile>/OptGuideOnDeviceModel`, so keep the profile directory between runs.

**Why:** "downloadable" reads like "unavailable here" to an unattended seat, which would report a measurable model as unmeasurable.
**How to apply:** before reporting the on-device model unavailable, dispatch a protocol click into a page whose handler calls `create()`, and read the `downloadprogress` events.
