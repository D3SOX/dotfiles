---
name: full-stop
description: Trigger this if the user says 'full stop', even as a closing "Full stop." that reads like emphasis.
---

# Full Stop

Do the same work as [full-send](../full-send/SKILL.md), but stop with the PR
ready for the user to merge. Follow its steps, proof, review, and babysitting.
A "full stop" request grants its permissions, including the test permission
and the dev server ban, except merging. The rules below take precedence.

## No merging

- You may commit, push, rebase, fix conflicts, and use `--force-with-lease` on
  this task's branch.
- Never merge, enable auto-merge, push to the default branch, bypass branch
  protection, or delegate those actions.
- Disable existing auto-merge before work begins and check again before each
  push. Report it. If you cannot prevent automatic merging, report the blocker
  before proceeding.

## Stop at the gate

Use full-send's merge gate as the readiness check, with a handoff instead of
its merge and report steps. Proof and review must cover the final diff;
recheck behavior changes and meaningful conflict fixes before handoff.

Fetch the target branch and check the live PR's head, base, checks, reviews,
and mergeability. Confirm it is open, not a draft, and not set to merge without
the user. If someone else merged it, report that instead.

- **Ready to merge:** the merge gate passes. Leave the PR open and unmerged.
- **Waiting for required approval:** only human approval remains. Confirm that
  this is the actual blocker.
- **Blocked:** explain what prevents readiness, what you tried, and what is
  needed. Follow full-send's rules for asking the user.

In T3 Code, call `unwatch_pull_request` before the handoff or a question.
Report the PR link, final head, verdict, proof, reviewer outcome, remaining
risks, and whether the PR is still open and unmerged.
