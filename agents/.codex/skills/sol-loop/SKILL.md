---
name: sol-loop
description: Use when the user says "sol-loop" or "sol loop", or another skill or instruction tells you to run it.
---
# Sol Loop

Have GPT Sol review your changes in a loop, before or after opening a PR. If the user names another reviewer model, use it instead; "Sol" below means the reviewer. You own the code; Sol only reviews it. Make the smallest changes that satisfy valid findings, watch for scope creep, and push back when Sol is wrong.

## Budget

- 3 rounds: round 1 reviews the full change, later rounds only what changed since the previous round plus open findings.
- Extend to 5 only while a blocker or should finding stays open with evidence and involves security, permissions, auth, data loss, migrations, or state/concurrency, or if the user asks.
- Stop early when Sol approves or a round returns only nits. Declined nits, comment-, doc-, or format-only fixes, and deleted or trimmed tests need no new round.
- One reviewer at a time. Never run rounds in parallel or edit scoped files during a round, because Sol reads the same checkout.
- Don't push during the loop.

## Scope

Before round 1:

1. Run `git status --short`. Never stash, discard, or include unrelated changes. If the change can't be separated from unrelated work by paths, stop and ask.
2. After `git fetch origin`, find the base:
   - Open PR: `gh pr view <n> --json baseRefName,headRefOid`. Confirm `HEAD` is the PR head, or ahead only by this change. Base: `git merge-base HEAD origin/<baseRefName>`.
   - Local change: `git merge-base HEAD origin/<default-branch>`.
3. The change is base to working tree plus untracked files, limited to its paths. Use the same diff command every round.
4. Write down the intent and what's out of scope in one or two sentences each.
5. Run the checks covering the change (typecheck, lint, tests). Don't send code the change breaks. Note missing or already-failing checks in the brief.
6. Record `git diff --shortstat <base>` to compare the size at the end.

## Rules for findings

- Verify every finding and its severity yourself. Another code path, a rare case, a small cost, or a bare request for a test is a nit, whatever Sol labeled it.
- Agree: make the smallest fix, preferring deleting or narrowing code over adding a lock, cache, helper, or option. Fix the case that happened and prove the fix. Keep a new test only if it meets the bar for permanent tests in your instructions, never for a nit.
- Disagree: explain why with evidence (file:line, a test, or output).
- Decline in one line, as follow-ups: nits, style, extra docs or comments, speculative hardening, refactors of untouched code, and issues that predate the change.
- After each round of fixes, rerun the checks and `git diff --shortstat <base>`. If the reviews grew the diff, cut it back before the next round.
- Hold your position when you're right. Repetition doesn't make a finding correct; never agree just to end the loop.

## Calling Sol

In T3:

- Call `orchestrator_capabilities` and pick the newest Sol model on the `codex` provider, skipping `gpt-6.2-sol` (use `gpt-6.1-sol` until a newer Sol is out), unless the user named a model or version. Record the provider, model, and effort.
- Start each round with a fresh `delegate_task`: `role: "review"`, `isolation: "shared"`, `mode: "async"`, `options: {"reasoningEffort": "high"}` (`xhigh` for risky changes), `clientRequestId: "sol-loop-<branch>-r<round>"`, stable across retries of the round. Carry context in the ledger, not in Sol's previous conversation. Never use `t3_thread_send`, `create_threads`, or `t3_thread_launch` for reviews.
- Keep the `taskId` and end the turn; the completion notification wakes you. Don't poll or start a second reviewer.
- If `codex` fails on usage limits, retry the round once on `codex_second`, only if it lists a Sol model.

Outside T3, run the Codex CLI read-only in the background and wait for the completion notification. Pass the model with `-m`, picked by the same rule, because `~/.codex/config.toml` may default to `gpt-6.2-sol`. For a user-named non-Codex model, use a read-only native subagent instead.

```sh
codex exec -s read-only -m <model> -c model_reasoning_effort=high --ephemeral \
  -o "$TMPDIR/sol-r<round>.md" - < "$TMPDIR/sol-prompt-r<round>.md" 2> "$TMPDIR/sol-r<round>.log"
```

Take the model from the log's `model:` line, then delete all three files once you've read the result.

Never substitute a model the user didn't name. If no route runs it, report the blocker. A timeout, an error, or a missing reply is never approval. If a round fails, cancel it, confirm it stopped, and restart it once with the ledger; if it fails again, report the blocker.

## Prompt

Every round's prompt must stand on its own, because Sol gets no history:

```
Review only. Do not edit, commit, push, comment on PRs, or start subagents.
Repo: <abs path>  Base: <sha>  PR: <n, if open>
Intent: <intent>  Out of scope: <scope>  Checks: <results>
Diff: git diff <base> [-- <paths>]; read untracked files from git status --short.
Read the surrounding code. Find bugs, broken callers, and mismatches with the intent.
Skip style unless it hides a bug. Hold the change to the smallest that meets the intent,
and flag code, guards, or low-value or redundant tests the intent doesn't need
(say whether to delete, trim, or fold them). Ask for a test only when you name the
realistic regression it would catch and why existing checks miss it.
Severity: blocker = the intended case is wrong. should = a real bug that callers will hit,
within the intent. nit = everything else, including other paths, rare cases, small
performance costs, and extra compatibility.
Reply with one finding per line, using stable IDs across rounds:
S1 [blocker|should|nit] <file>:<line> <claim>. Failure: <concrete scenario>. Fix: <suggestion>
End with exactly one line: VERDICT: APPROVE or VERDICT: CHANGES
```

From round 2 on, also send the ledger, the hunks you changed since the last round, and: "Review only the open IDs and the code changed since the last round. Mark each earlier ID `resolved` or `still open: <reason>`. Accept or contest each declined or disputed finding with a reason. Raise new findings elsewhere only if they're blockers."

Start another round only if budget remains and a blocker or should finding is open, behavior code changed, or Sol's approval doesn't cover the current behavior diff.

## Ledger

Keep it in the thread, not in a file, one row per finding:

`S<n> | severity | file:line | summary | fixed / disagree: evidence / declined: reason / open`

After each round, post a short update: round number, verdict, and what you fixed, disputed, or declined.

## Finishing

- **Agreed:** Sol approves the current behavior diff, no blocker or should finding is open, and you have no concerns of your own.
- **Stuck:** a finding is still disputed after two replies, or the budget ran out (which is not approval). Give both sides in 2–3 lines each and let the user decide.

Run the relevant checks on the final state, then report: round count, model and effort, Sol's last verdict, diff size before and after, fixed findings, declined and disputed findings with reasons, follow-ups, and whether anything was pushed. Never soften or omit Sol's verdict.

Push only if the user asked you to push, ship, or update the PR. When you create or update a PR afterwards, add this above the model and harness blurb at the end of the description:

```md
Reviewed with sol-loop: <n> rounds with <model> on <effort>.
Sol verdict: <approved | changes requested: one-line summary of what remains and why>
```
