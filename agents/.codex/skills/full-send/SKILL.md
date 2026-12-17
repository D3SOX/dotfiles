---
name: full-send
description: Trigger this if the user says 'full send'.
---

# Full Send

Complete the task end-to-end, from its current state to a merged PR. The user
is not watching: your updates and final message go unread until long after you
stop. Assume this autonomy only when the user clearly asked for "full send" or
invoked a skill that grants it (such as `upstream-merge`).

## Permissions granted

- Merge the PR once the merge gate passes.
- Force-push the PR's own branch with `--force-with-lease` after a rebase.
- Use the test methods that Proof needs without asking first, including
  computer use, browser automation, simulators and devices, screenshots, and
  visual checks. This overrides ask-first or leave-it-to-the-user test rules,
  not rules on how to test (the right command, fixture, or check). If a
  preferred method cannot prove the change, use a gated one. List the method
  in the report.
- Never run dev server commands (e.g. `bun run dev`), even for proof.

The test permission covers only this task's tests. It grants nothing listed
under "Asking the user" and does not bypass harness or system approval
prompts.

## Steps

1. **Finish the change:** the smallest change that meets the goal. Fix the case
   that happened and verified copies of the same bug, not every case that
   could happen.
2. **Prove it:** get proof for every change (see "Proof").
3. **Get feedback (opt-in):** only if the user asked for a Sol loop (e.g. "full
   send with sol loop"), run `sol-loop`. Full send counts as a request to
   push. If the loop ends stuck without an open blocker, continue and give the
   dispute in the report; with an open blocker, ask.
4. **File the PR** with `file-pr`.
5. **Babysit the PR** with `babysit`. Fix real findings and CI failures, and
   prove each fix before you push it.
6. **Merge** when the merge gate passes, then delete the PR's remote branch
   unless GitHub already did.
7. **Report:** the PR link, merge commit, proof, and each decision you made for
   the user.

Stay active from step 1 to step 7; ending your turn while checks or bots are
pending stops the work, because nobody will prompt you again. Wait with
`watch_pull_request` in T3 Code, elsewhere with `gh pr checks <n> --watch` in
the background. If you stop before the merge, call `unwatch_pull_request`
first.

## Proof

Proof is evidence you observed yourself in this session. Use the most direct
one the change allows:

- Reproduce the original failure, apply the fix, then watch the same
  reproduction pass.
- Run the checks the repo's CI runs (typecheck, lint, tests).
- Write a test that fails without the fix, when the repo has a test setup.
  Keep it only if it meets the bar for permanent tests in your instructions.
- For UI and runtime behavior, build the app and look at the change, using the
  lab skills where they apply. Green mocked tests do not prove the user
  experience. Attach screenshots to the PR when they help.

If you cannot prove a change, ask the user.

## Merge gate

All true on the latest commit:

- Proof covers every change in the diff.
- Required checks are green.
- Review bots have finished, including CodeRabbit where the repo uses it, and
  each finding is fixed or dismissed with a written reason. Ignore automated
  "needs human review" requests if you have high confidence in the change.
- No human review still requests changes.
- GitHub reports the PR as mergeable. When the branch is behind, rebase only
  if it conflicts or branch protection requires up-to-date branches, not
  because both sides touched the same files; otherwise merge as is and let the
  post-merge run on the default branch cover the combination.

Merge with the method the repo's instructions name, else squash when the repo
allows it. Never copy the method from recent history: upstream syncs and other
merges that must keep ancestry use merge commits, and copying them spreads
merge commits to PRs that don't need them. Use a merge commit only when the PR
must keep its commits' ancestry, such as an upstream merge. Merge through
branch protection as configured, never with `--admin` or other bypasses.

## Asking the user

A question in a normal message goes unseen and the thread looks done. Ask with
the harness's question tool (`AskUserQuestion` in Claude Code,
`request_user_input` in Codex) and put all context in it: the PR link, the
blocker, and the options with your recommendation first.

Ask only when you cannot continue alone:

- You cannot prove the change.
- The merge gate cannot pass, and you cannot fix that yourself.
- The next step is outside the grant: deleting data, touching production,
  changing things outside the repo, closing a PR, or force-pushing any other
  branch.
- The goal is ambiguous in a way that changes the result.
- Another PR makes this one obsolete.

Decide everything else yourself and list those decisions in the report. If no
question tool is available or it returns no answer, leave the PR open and
unmerged, and start your final message with the question.
