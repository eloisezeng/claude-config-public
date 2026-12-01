---
name: a-chosen-options-premise-may-be-false
description: An option a person CHOSE carries a premise nobody measured, and implementing it faithfully ships words that presuppose a fact the code cannot know
scope: global
metadata:
  type: feedback
---

An option written into a decision document is a RECOMMENDATION plus a PREMISE, and only the recommendation was ever reviewed.
The premise rides along in a subordinate clause — "say it in the panel, since the panel knows the site there (it can read the active tab)" — and it reads as background rather than as a claim, so neither the author nor the person choosing between options ever tests it.
Implementing the option faithfully then ships copy that presupposes a fact the code cannot supply.

**Why:** the premise is usually the reason the option was preferred, so it is load-bearing for the CHOICE and invisible in the WORK.
Measured 2026-11-28 on the your-extension-project extension: the chosen option for a page-access notice said the panel knows the site, and the drafted line was "Your change to this site is saved. your-extension-project needs access to this page to show it."
With no `tabs` permission in the manifest, Chrome withholds `tab.url` for exactly the tabs the extension has no host access to — which is the very state the line exists for — so the panel's own `chrome.tabs.query` answered the site's tab with `url: null`.
The line named a site the code could not know and a change it could not know was for that page.

**How to apply:** before writing one word of a chosen option, underline every FACT its wording assumes about what the code can see, and run each one in the real environment, in the state the feature is FOR rather than the state your fixture is in.
The same withheld value is usually the SIGNAL the feature needs, so a false premise typically hands you a better implementation than the true one would have: here the withheld address is what the notice reads, and it covers every reach-path at once instead of one.
Rewrite the copy to say what is true of every state the feature covers, ship the decision-maker's other words unchanged, and record the measurement and the wording change under the heading the requirement's own marker names, so the reviewer meets it where they already have to look — never only in a commit message.
Related: [[an-inherited-environment-fact-is-a-stale-measurement]], [[a-briefs-cause-plus-wait-is-a-hypothesis-you-can-sit-inside]], [[verify-claims-against-artifacts]].
