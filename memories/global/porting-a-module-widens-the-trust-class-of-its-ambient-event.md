---
name: porting-a-module-widens-the-trust-class-of-its-ambient-event
description: "a module ported from a single-site script into a surface that runs on ANY site keeps listening for the host's CUSTOM event, which is now attacker-dispatchable, and a provenance guard cannot fix it because isTrusted is false for the GENUINE event too — gate on the STATE CHANGE the event claims, as a required parameter so the compiler censuses every construction site"
metadata:
  node_type: memory
  scope: global
  type: feedback
---

A module written for ONE site listens for that site's own custom event, and its author never had
to ask who may dispatch it, because the only script on the page was the site's. Mount the same
module in a surface that runs on whatever site the person asked about, and that event becomes an
input any page's script can write. Nothing in the port changes, so nothing in the diff shows it:
the listener, the event name and the tests are all identical, and the code now has an
attacker-controlled trigger for whatever the event drives. Ask of every ambient input in a ported
module who may now produce it, because the port is exactly where the answer changed.

**A provenance guard cannot close it, and it looks as though it can.** `event.isTrusted` is true
only for events the user agent itself generated, and an application announces its own navigations,
its own route changes and its own lifecycle from its own code — so the GENUINE event carries
`isTrusted: false` byte-for-byte as a hostile one does. A guard written on it passes its own test
and refuses every real case, which is the costly shape: the feature is dead and the test is green.
Measured 2026-11-30: an automated review of a Chrome extension's content script proposed exactly
that check for YouTube's `yt-navigate-finish`.

**Gate on the STATE CHANGE the event claims instead**, which is observable and which a hostile
dispatcher cannot fake without doing the thing. A navigation event is a claim that the page moved,
so compare the page's address to the one the live generation was built for and do nothing when
they agree: a storm of announcements over one page becomes a no-op, and a real navigation still
acts. The remaining amplification — a page that genuinely moves its own address in a loop — belongs
to a rate limit in the receiving process, not to the listener, and is reported rather than
half-fixed where that process is somebody else's file.

Make the state reader a REQUIRED parameter rather than an optional one with a default, because that
is what turns the compiler into the census: it named all nine construction sites at once
(measured), every one a test. Then read what each of those rows was ASSERTING, because the gate
inverts them — a row that fired the event WITHOUT moving the state used to mean "the host
announced a change" and now means "nothing happened", so every such row must move the state first
or it quietly asserts the opposite of its own title while staying green. Clear the stored state
whenever nothing is mounted, or a stop leaves the last value behind and the next announcement for
that same state reads as "no change", so a stopped owner can never start again.

Related: [[a-trusted-event-guard-swallows-every-synthetic-click]] ·
[[an-ambient-reader-is-not-covered-by-an-injected-value]] ·
[[encode-the-invariant-in-the-shape-not-another-guard]]
