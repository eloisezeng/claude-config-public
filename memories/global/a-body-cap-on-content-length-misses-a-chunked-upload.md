---
name: a-body-cap-on-content-length-misses-a-chunked-upload
description: A request-size limit read from Content-Length, or measured after arrayBuffer()/read() has already buffered the body, bounds only an HONEST client — a chunked request declares no length, so the body is fully in memory before anyone looks; count the STREAM and cancel at the cap, and let the refusal carry a count and no bytes
scope: global
metadata:
  type: feedback
---

A size limit on an incoming request has two tempting implementations and both are the same mistake at different distances.
Reading `Content-Length` trusts a number the client chose.
Calling `arrayBuffer()`, `text()` or an equivalent and measuring afterwards is worse: the body is already in memory, so the check reports a size it can no longer refuse the cost of.

**The input that defeats both is a chunked request, which declares no length at all.**
It is not exotic: chunked transfer encoding is how HTTP sends a body of unknown size, and some clients use it by default.
A `Content-Length` pre-check simply does not fire, and the buffering call accepts whatever the platform's own request ceiling allows — which on a small serverless runtime can be most of its memory.

Count the stream instead.
Read chunks, keep a running total, and the moment the total passes the limit **cancel the reader** rather than draining the rest to find out how big it was.
Memory is then bounded by the limit plus one chunk, whatever the sender declares or omits.
Keep the `Content-Length` pre-check in front of it, because refusing an honest oversized request without reading a byte is still cheaper — but as an optimisation, never as the bound.

**Do not refuse a body merely for having no `Content-Length`.** Once the cap is on the stream, that refusal costs legitimate clients something and buys nothing.

Two things make the guarantee durable rather than momentary.
The refusal result should carry a COUNT and no bytes: a result holding the body puts it one interpolation away from the error message a caller reads back, and "this endpoint never repeats what you sent" then depends on every future author noticing.
And the test fixture must declare no length and arrive in several pieces — assert that it declares none, or the row is testing the header check again — and must assert the reader STOPPED at the cap rather than draining the upload.
