---
name: a-command-line-loaded-extension-may-never-load
description: "Chrome 158 ignores --load-extension, so a probe aimed at another extension reads its own subject's ABSENCE as that extension's refusal — load unpacked over the DevTools protocol and prove the subject present three ways before believing any refusal"
metadata:
  node_type: memory
  type: feedback
  scope: global
  originSessionId: fa06b3f8-e535-4b3c-b8de-d54dcc9f9911
  modified: 2026-11-29T00:29:54.181Z
---

Asking "can a web page reach extension X?" is a refusal probe, and its failure mode is that X was never there.
`--load-extension` is INERT in Chrome 158 (it was still inert with `--disable-features=DisableLoadExtensionCommandLineSwitch` and with `extensions.ui.developer_mode` seeded true in the profile): nothing loads, `chrome.runtime` is simply `undefined` on the page, and `sendMessage` to X fails with the SAME `"Could not establish connection. Receiving end does not exist."` that a real policy refusal gives.
Two runs read as a clean "a page cannot reach X" while the browser held no extensions at all.

The working loader is the DevTools protocol: launch with `--remote-debugging-port=<p> --enable-unsafe-extension-debugging`, open the `webSocketDebuggerUrl` (Node 24 has a global `WebSocket`), and call `Extensions.loadUnpacked` with the directory path.
A store-downloaded package keeps its real id because its `manifest.json` carries a `key` field, so the unpacked copy loads as the same id the real install has; strip only the packaging-only `_metadata` directory, which Chrome refuses by name.
A Web Store package itself comes from `https://clients2.google.com/service/update2/crx?response=redirect&prodversion=<v>&acceptformat=crx3&x=id%3D<id>%26uc`, and a CRX3 is a 12-byte header plus a header of the length at offset 8, then a plain ZIP — which is the substitute when macOS privacy protection refuses `~/Library/Application Support/Google/Chrome/` (`Operation not permitted`, sandbox off as well).

Prove the subject PRESENT in the same session before reading any refusal, and give the probe a control of the same SHAPE:

- present: `chrome.management.getAll()` lists it `enabled: true`, and the page fetches one of its `<all_urls>` web-accessible resources with status 200.
- page-to-extension control: your own extension whose `externally_connectable.matches` holds the test page's origin, answering the same `sendMessage` from the same page.
- extension-to-extension control: a THIRD extension with `externally_connectable: {"ids": ["*"]}`. "Message myself" is not a control — `sendMessage(chrome.runtime.id, …)` from a service worker fails for its own reason, so subject and control return the identical error and the probe distinguishes nothing.

Serve the test page on a port you confirmed free and address it as `127.0.0.1`, never `localhost`: a sibling session's IPv6 wildcard listener on the same port answers `localhost` first, so `curl` and Chrome both reached somebody else's server while mine sat bound on `127.0.0.1` with zero requests.

Chrome's manifest rule is what the measurement confirms: `externally_connectable.matches` empty or unspecified means no web page may connect, and `ids` empty or unspecified means NO extension may connect, so declaring `matches` alone shuts every other extension out — see [[absence-needs-a-probe-that-could-see-presence]] and [[a-control-must-match-the-probes-shape]].
