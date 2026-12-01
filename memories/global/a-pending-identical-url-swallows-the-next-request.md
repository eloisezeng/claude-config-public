---
name: a-pending-identical-url-swallows-the-next-request
description: A browser serves a second request for a URL already in flight from that one fetch, so a server-side hit count cannot witness that a fresh request was started
metadata:
  type: reference
  scope: global
---

When a page asks for a URL whose request is STILL PENDING, the browser answers both from the one
fetch rather than opening a second connection.
A test that corroborates "the loader started a fresh request" by counting lines the test server
received therefore reads one fewer than it expects, and the failure accuses the code of joining a
stale request when it did nothing of the kind.

Measured while pinning a loader's timeout: after a bounded request expired and released its
in-flight entry, a plain `load(year)` DID create a new promise and append a new `<script>`, and
the server still saw only two requests, because the page's own first request for the identical
URL had never been answered. A five-second bounded poll for a third line never found it.

Two consequences:

- The claim "a fresh request was started" is about the LOADER, so assert it on the loader's own
  contract — the returned promise is not the settled one — and not on the wire.
- Where a line on the wire is wanted as corroboration, make the second request carry a
  distinguishing query (the retry/cache-busting suffix the product already appends), which is the
  only version of the request the browser cannot coalesce.

Read the same way round too: a request count that does NOT grow is not evidence that a request was
not made.
