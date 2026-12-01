---
name: a-suite-connection-reset-names-a-rebound-port
description: A test suite's intermittent ECONNRESET is usually a port REBOUND after release by one of several runner processes, so the cure is allocating each port once per process, never a bigger timeout or a retry
metadata:
  type: feedback
  scope: global
---

A test helper that picks a port by walking from a FIXED first port hands out the same low port to every caller, and a runner that gives each test file its own process makes several of them do it at once.
Each file then releases a port and binds it again moments later, so a client can reach a listening socket another process is still draining, and that socket RESETS the connection.
The symptom is `read ECONNRESET` on a freshly opened socket, and it accuses whichever test happened to be posting — in one measured suite the red landed on two unrelated files across six runs, with two runs fully green.

Read the symptom precisely before theorising: a reset is a connection the server ACCEPTED, which rules out "the server failed to start" and rules out a connection refused.
Then instrument OWNERSHIP rather than reasoning about it — print the process id and the port on every bind, release and failed bind — because the trace settles in one run what argument cannot: two processes binding one port repeatedly with NEITHER ever seeing `EADDRINUSE` is the whole diagnosis.
Three plausible mechanisms were measured and refuted first, and each cost a round: a pooled client connection (Node's `fetch` opens a new socket per request, proved by a server printing the client's port), a port rebound inside one process with no sibling running, and a per-process START offset alone, which moved the rate from 2 of 8 to 3 of 8 because both processes still walked into each other's RELEASED ports and was therefore reverted.

The cure is to allocate the resource ONCE per process: start at an offset derived from the process id and never return to a port this process has used.
Never cure it with a longer timeout, a retry in the client, or a re-run, each of which hides a reset that could equally be a product defect.
Prove the cure on its own deterministic observable — several binds and releases in one process must return DISTINCT ports — because a green rate cannot show a cure, and arm that assertion as a mutant restoring the single port so it is not green vacuously.
