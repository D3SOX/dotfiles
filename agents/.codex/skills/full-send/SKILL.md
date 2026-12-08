---
name: full-send
description: Trigger this if the user says 'full send'.
---

# Full Send

If the user triggered this, it's because they are not watching this thread, and
they want you to complete the work end-to-end autonomously. Your updates and
your final message go unread until long after you stop. You own the work from
its current state to a merged PR.

If the user did not explicitly request "full send" in some clear way, or invoke
a skill that grants it (such as `upstream-merge`), do not assume full autonomy. If they did, everything below applies.

The user grants you permission to:

- Merge the PR once the merge gate passes.
- Force-push the PR's own branch with `--force-with-lease` after a rebase.
- Use the test methods that Proof needs, without asking first.

## Testing permission

A "full send" request is the permission. If a project file or other
instruction says to ask before a test method, or to leave testing to the
user, this request replaces that rule for this task.

That includes ask-first rules for computer use, browser automation,
simulators and devices, screenshots, and visual checks. Use the method that
gives direct proof. List it in the report.

It does not lift the ban on dev servers. Never run dev server commands
(e.g. `bun run dev`), even for proof.

Rules about how to test still apply. Follow rules that name the correct
command, fixture, or check. This permission only removes the ask-first or
leave-it-to-the-user step. If a preferred method cannot prove the change,
use a gated method under this permission.

It covers only the tests needed for this task. It does not add permission
for the steps under "Asking the user", such as production changes or data
deletion. It also does not bypass a harness or system approval prompt if
one appears.

## Steps

1. **Finish the change.** Complete the goal from the user's request with the
   smallest change that works. Fix the case that happened and verified copies
   of the same bug, not every case that could happen.
2. **Prove it.** Get proof for every change you made. See "Proof".
3. **Get feedback** (opt-in). Skip this step unless the user asked for a Sol
   loop (e.g. "full send with sol loop"). If they did, use the `sol-loop` skill
   to verify changes. Full send counts as a request to push. If the loop ends
   stuck without an open blocker, continue and give the dispute in the report;
   with an open blocker, ask.
4. **File the PR** with the `file-pr` skill. Add one short line to the
   description that says how you proved the change.
5. **Babysit the PR** with the `babysit` skill. Fix real findings and CI
   failures. Get proof for each fix before you push it.
6. **Merge** when the merge gate passes, then delete the PR's remote branch
   unless GitHub already did.
7. **Report** in your final message: the PR link, the merge commit, your proof,
   and each decision you made for the user.

Stay active from step 1 to step 7. If you end your turn while checks or bots are
pending, the work stops, because nobody will prompt you again. In T3 Code, wait
with `watch_pull_request`, so something wakes you when the PR changes.
Elsewhere, run `gh pr checks <n> --watch` in the background. If you stop before
the merge, call `unwatch_pull_request` first.

## Proof

Proof is evidence you observed yourself in this session: command output, a
reproduction, a screenshot. Use the most direct proof the change allows:

- Reproduce the original failure, apply the fix, then watch the same
  reproduction pass.
- Run the checks that the repo's CI runs (typecheck, lint, tests).
- Add one focused test that fails without the fix, when the behavior has none
  and the repo has a test setup.
- For UI and runtime behavior, build the app and look at the change, using the
  lab skills where they apply. Green mocked tests do not prove that the user
  experience works. Attach screenshots to the PR when they help.

When you cannot find a way to prove a change, you do not have full confidence.
Ask the user.

## Merge gate

Full confidence means all of these are true on the latest commit:

- Your proof covers every change in the diff.
- Required checks are green.
- Review bots have finished, including CodeRabbit where the repo uses it, and each finding is fixed or
  dismissed with a written reason.
- No human review still requests changes.
- GitHub reports the PR as mergeable. If the branch is behind the default
  branch, rebase only when it conflicts or branch protection requires
  up-to-date branches, not because both sides changed the same files;
  otherwise merge without rebasing, and rely on the post-merge run on the
  default branch to cover the combination. Skip this check when the base
  branch has a merge queue, because the queue tests the PR on top of the latest
  base.

Merge with the method the repo's instructions name. If they name none, squash
when the repo allows it. Never copy the method from recent history: upstream
syncs and other merges that must keep ancestry use merge commits, and copying
them spreads merge commits to PRs that don't need them. Use a merge commit only
when the PR must keep its commits' ancestry, such as an upstream merge. Merge
through branch protection as configured. Never use `--admin` or other bypasses.

If the base branch has a merge queue (`gh pr merge --help` names it, and
`gh api graphql` shows `mergeQueue(branch:)`), queue the PR with
`gh pr merge <n>` and no merge-method flag:

- Queue it only after the whole merge gate passes. While required checks are
  pending, the command turns on auto-merge, which can queue the PR before
  review bots such as CodeRabbit finish, because they are not required checks.
- Don't rebase or push while the PR is queued unless a fix needs it. A push
  removes the PR from the queue.
- The queue tests one PR at a time, so the wait can take hours. Stay until
  GitHub reports the PR as merged.
- When its queue run starts, run `gh run watch <id> --exit-status` in the
  background so a failure wakes you. A PR watch may not report queue
  failures, because they belong to a temporary merge commit. Find the run with
  `gh run list --event merge_group --json databaseId,headBranch` and the
  `gh-readonly-queue/<base>/pr-<n>-` branch prefix.
- If the PR leaves the queue without merging, read the failed run's logs, fix
  the cause, prove the fix, push, and queue it again.

You can ignore automated reviews that request "needs human review" if you have
high confidence in your changes.

## Asking the user

A question in a normal message goes unseen, and the thread looks done. To ask
the user something, use the harness's question tool so the thread shows that
it is waiting: `AskUserQuestion` in Claude Code, `request_user_input` in Codex,
or the question tool your harness has. Put all the context in the question:
the PR link, what blocks you, and the options with your recommendation first.

Ask only when you cannot continue alone:

- You cannot prove the change.
- The merge gate cannot pass, and you cannot fix that yourself.
- The next step is outside the grant above: deleting data, touching production,
  changing things outside the repo, closing a PR, or force-pushing any other
  branch.
- The goal is ambiguous in a way that changes the result.
- Another PR makes this one obsolete.

Decide everything else yourself with sensible defaults, and list those decisions
in the report.

If no question tool is available, or the tool returns no answer, take the safe
path: leave the PR open and unmerged, and start your final message with the
question.
