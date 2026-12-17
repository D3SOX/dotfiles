---
name: modernize
description: >-
  Use when the user says "modernize" or asks to bring an old PR up to date with
  its base branch.
---

# Modernize

Modernize the idea, not just the branch. A clean rebase does not prove the PR
still belongs in the product.

## Guardrails

- Fetch origin for your branch, the base branch, and related branches first.
  Don't pull into or switch branches in the active worktree.
- Treat existing worktree changes as user-owned. Use a disposable worktree if
  the active one is dirty or in use.
- Modernizing authorizes rebasing and updating the PR branch with
  `--force-with-lease` against the pre-rebase head SHA, never an unqualified
  force push. It does not authorize merging, closing, changing the base, or
  expanding scope.
- Post PR comments only if the user asked, with `leaving-github-comments`.

## Check intent and drift

Record the PR's URL, state, base, head repository and branch, head SHA, author,
checks, and review state. Read its title, body, linked issues, commits, review
threads, and full diff, and state the smallest coherent goal it pursued before
judging the implementation. Record the merge base with the PR's actual base
branch.

Inspect what landed on the base since the PR diverged, and search merged and
open PRs when titles, code paths, or behavior suggest a replacement or
competing implementation. Look beyond overlapping lines:

- Has the same user-facing problem already been solved?
- Did APIs, types, schemas, dependencies, or architectural boundaries change?
- Do both sides now claim the same behavior or invariant?
- Was the touched code deleted, moved, or intentionally simplified?
- Would landing it restore old behavior or create two ways to do the same
  thing?
- Is the benefit still worth the maintenance cost?

No conflicts in Git does not make a PR current.

## Choose a disposition before pushing

- **MODERNIZE:** the goal is useful and the implementation still has the right
  shape. Rebase a branch or disposable worktree at the recorded head onto the
  fetched base. Resolve conflicts by the PR's intent and the base's newer
  invariants; if a conflict reveals a product or architecture disagreement,
  reconsider the disposition instead of guessing. Check `git range-diff` and
  the final diff for lost behavior or reintroduced old behavior, run focused
  checks (separating real failures from pre-existing or infrastructure ones),
  and push with the lease. If the lease fails, fetch and reassess.
- **REWORK:** the goal holds, but a mechanical rebase keeps the wrong
  implementation. Explain the smallest credible rewrite and stop before
  pushing unless the user asked for the rework.
- **CLOSE:** superseded, obsolete, directionally wrong, or not worth its cost.
  Cite concrete evidence and stop. Don't rebase it, and don't close it without
  explicit permission. Age alone is no evidence, and sunk effort is no reason
  to keep a PR alive.

Never merge the PR.

## Report

Lead with `MODERNIZE`, `REWORK`, or `CLOSE` and the reason, then give the PR
link, meaningful base-branch changes, conceptual conflicts (or that none were
found), the rebase and push result, checks and results, and the remaining
decision or work. Separate observed facts from judgment, and say what you could
not verify.
