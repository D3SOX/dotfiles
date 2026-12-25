---
name: babysit
description: >-
  Keep a PR merge-ready by triaging comments, resolving clear conflicts, and
  fixing CI in a loop. Use when the user asks to babysit, watch, or monitor a PR.
---
# Babysit PR

Get the PR to a merge-ready state: check its status, comments, and latest CI, and resolve issues until it is ready.

1. **Conflicts:** Update the branch from its base only when it conflicts or a required check needs the newer base. Follow the calling skill's rebase rules; without one, merge the base in instead of rebasing. Resolve conflicts preserving the intent and correctness of both sides; if intents conflict, abort the merge and ask. If an overlapping PR makes this one obsolete, stop monitoring, report it, and ask before closing the PR unless closure was explicitly authorized.
2. **Comments:** Act on every thread whose last comment is not your reply, resolved or not, since bots reply to threads you already resolved.
   - Read each comment body in full and never cut it with `head` or `tail`; bots put the request between their analysis and their footer. Skip collapsed `<details>` blocks, such as walkthroughs and review bots' "Prompt for AI Agents" sections, which only repeat the visible finding. Beyond the body, read only the location or URL you need, not the whole JSON payload.
   - Verify each bot finding against the source and fix real ones. Reply with a written reason to feedback not worth addressing. Use `leaving-github-comments` for every reply.
   - Every bot thread you answer ends resolved, including outdated ones: a fixed thread after pushing the fix and replying with the commit, a dismissed one right after the reply. Resolve in the same step as the reply (`pull_request_respond` with `resolved: true`, or the `resolveReviewThread` mutation outside T3 Code). Some bots (CodeRabbit) resolve their own threads and others (Codex) never do, so resolved threads don't mean yours are done.
   - Resolve a human reviewer's thread only after fixing what they asked; if you disagree, reply and leave it open. Leave a thread open when it needs the user's decision, and say so in your report.
3. **CI:** Fix failures, including flaky tests and failures unrelated to the change, in this PR unless the project's instructions send such fixes elsewhere (e.g. straight to the default branch). For a seemingly unrelated failure, first check whether the branch is behind its base, since another PR may have fixed it. Rerun infrastructure failures you cannot fix. Never weaken CI checks or workflows to make failures pass; report that instead.

Stop when required CI and review bots pass on the latest commit, actionable feedback is handled, every bot thread you answered is resolved, and the PR has no conflicts.

Rules:
- Before ending any turn, list the PR's unresolved threads and resolve each bot thread whose last comment is your reply.
- In repos I don't maintain, only watch and report. Don't push, reply, or resolve threads there.
- Keep the PR within the user's original goal: address real shortcomings, avoid scope creep. Prove each fix before pushing, and add a test for a finding only when it meets the bar for permanent tests in your instructions.
- Bundle follow-up changes and review fixes into one push when review bots are not rate-limited. Before pushing, check for a new bot review and include its fixes.
- Only the thread that owns the PR watches it. Delegated children (Sol rounds, reviewers, any `delegate_task` child) never call `watch_pull_request`.
- Back up the watch with a timer, since it can miss an event or wait for one that never comes. When you start `watch_pull_request`, also create a `schedule_task` on this thread with a 2-hour interval. Its prompt: read the PR's required checks, reviews, unresolved threads, and conflicts from the host, handle whatever the watch missed, and delete this task if the PR is merged, closed, or no longer watched. Delete the task with `delete_scheduled_task` when you merge or call `unwatch_pull_request`.
- If a required check still doesn't exist on the head commit 30 minutes after a push, GitHub never started it: push an empty commit to trigger it.
- A pending bot review, approval, or rate limit is no reason to stop watching or hand the PR back.
- Outside T3 Code, wait for checks with `gh pr checks <n> --watch` in the background.
- When an event needs no action, end the turn without a message. Never post or say "still waiting".
- If `gh pr view` or `gh pr checks` hits the GraphQL rate limit, use REST: `gh api repos/<owner>/<repo>/pulls/<n>` and `gh api repos/<owner>/<repo>/commits/<sha>/check-runs`.

CodeRabbit:
- Never trigger a CodeRabbit review via comment. My `D3SOX/coderabbit-review-queue` tool queues CodeRabbit reviews around its rate limit; your PR watch picks up the review when it lands. Other review bots don't go through it.
- With the repo's "Wait for other bots" setting on, `coderabbit-review-queue` holds the PR while other bots' threads are unresolved, so an answered but unresolved thread means CodeRabbit never reviews.
- Don't push while a CodeRabbit review is running.
