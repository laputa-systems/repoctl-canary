# Merge queue canary

This disposable repository tested GitHub merge groups on 2027-01-01.
The temporary ruleset has been removed. The test had no release or deployment job.

## What ran

The [workflow](https://github.com/laputa-systems/repoctl-canary/blob/7e26bcfe6ae83173a0500fdd54943790af8b141b/.github/workflows/queue.yml)
checked out policy from the event base, then checked out the combined revision
separately. [The check](https://github.com/laputa-systems/repoctl-canary/blob/7e26bcfe6ae83173a0500fdd54943790af8b141b/check.sh)
verified both identities, ancestry and the Actions checkout SHA. The ruleset
required `queue-contract` from GitHub Actions (App 15368), merge commits and
`ALLGREEN`. It allowed three concurrent builds and one to five entries per
merge, with zero minimum wait and a five-minute check timeout for this trial.

All three pull requests passed their individual checks. We queued #2, #1
and #3 in that order. The first member introduced a marker that deliberately
fails only on a merge group. Its two successors initially included that marker.

| Member | Initial combined revision | After eviction |
| --- | --- | --- |
| [#2](https://github.com/laputa-systems/repoctl-canary/pull/2) | [88866407 failed](https://github.com/laputa-systems/repoctl-canary/actions/runs/53062243956) | GitHub removed it for `failed_checks` at 00:29:21 UTC. We closed the PR. |
| [#1](https://github.com/laputa-systems/repoctl-canary/pull/1) | [ecf0d5ca failed](https://github.com/laputa-systems/repoctl-canary/actions/runs/53062245310) | [d849a1a2 passed and merged](https://github.com/laputa-systems/repoctl-canary/actions/runs/53062393325) |
| [#3, documentation only](https://github.com/laputa-systems/repoctl-canary/pull/3) | [bdc30449 failed](https://github.com/laputa-systems/repoctl-canary/actions/runs/53062246964) | [79463e3d passed and merged](https://github.com/laputa-systems/repoctl-canary/actions/runs/53062394797) |

The rebuilt #1 used the original base `7e26bcfe`. The rebuilt #3 used
`d849a1a2`. Both landed at exactly the tested combined revisions.
From each run's start to its final update, the five observations took
10, 11, 44, 45 and 49 seconds. Each failure included a deliberate 35-second
delay. The nearest-rank p99 of 49 seconds for these five runs cannot set a
timeout for a production workload.

## Restoration

The repository settings, Actions permissions, rulesets and effective rules
matched the pre-trial observations after rollback. The default branch had
no classic protection. We removed the temporary workflow and synthetic
files from the tip. The commits and pull requests above preserve the inputs
and outcomes. No production repository was enrolled.
