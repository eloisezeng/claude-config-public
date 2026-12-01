---
name: a-background-seat-can-lose-every-user-session-service
description: When a background seat's remote steps all start refusing, test raw IP routing against the per-user session services separately — losing configd/securityd/LaunchServices at once leaves routing perfect while every name, credential and TLS trust fails, each refusal accusing an innocent subject, and a dispatched successor inherits the same bootstrap namespace so re-dispatching cannot cure it
scope: global
metadata:
  type: feedback
---

A long-lived background agent's shells are children of one daemon, and they inherit that daemon's **bootstrap namespace**.
When the per-user session services become unreachable in that namespace, every remote step fails at once while the network itself is perfect, and no single error names the real cause.

**Separate ROUTING from the SERVICES before believing any of the messages.**
Measured on macOS 2026-11-23, with the shell sandbox disabled so the sandbox was not the subject:

| probe | answer | what it proves |
| --- | --- | --- |
| `ping -c1 1.1.1.1` | 0% loss, 7 ms | IP routing is fine |
| `dig @1.1.1.1 github.com` | answers | raw UDP to a resolver is fine |
| `curl --resolve host:443:<ip> https://host` | **HTTP 200** | the path to the service is open |
| `curl https://host` | `could not resolve host` | `getaddrinfo` is dead |
| `scutil --dns` | `No DNS configuration available` | **configd unreachable** |
| `gh auth token` | `no oauth token found` | **securityd unreachable** (keychain) |
| `git credential-osxkeychain get` | `failed to get: -50` | securityd unreachable |
| `GODEBUG=netdns=go gh api user` | `tls: … x509: OSStatus -26276` | securityd unreachable (trust) |
| `open -a Terminal` | `Unable to find application named` | **LaunchServices unreachable** |
| `ps` / `pgrep` under a sandbox | `sysmond service not found` | sysmond unreachable |

The daemons are still RUNNING (`configd`, `mDNSResponder`, both over a day old): they are unreachable, not dead, so a `ps` sweep says everything is healthy.

**Every refusal accuses the wrong subject**, which is what makes this cost hours: a merge wrapper says "check that origin is set and gh is authenticated", `git ls-remote` says "could not read Username … Device not configured", and `gh auth status` says "The token in default is invalid" — a verdict it reaches THROUGH a failed API call. The repository, the branch and the credential are all fine.

**`gh auth token` prints its failure to stdout**, and `no oauth token found for github.com account <user>` is 54 characters long, so a length check reads it as a token. Match the token's SHAPE (`gh?_*`), never its length.

**A dispatched successor inherits the fault.** One seat diagnosed "this seat lost its network" and handed off so a fresh seat could finish; the successor reproduced every symptom, because it was another child of the same daemon. The cures are outside the namespace: a command run from the user's own login shell, or a restart of the agent daemon.

The DNS half alone is bypassable with no host change — `GODEBUG=netdns=go` for a Go tool, and `GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.curloptResolve GIT_CONFIG_VALUE_0=host:443:<ip>` for git, which leaves no config file edited. The CREDENTIAL half is not bypassable, so say plainly that the step is the user's and name the one command, rather than editing her machine's DNS or keychain configuration from an unattended seat.
