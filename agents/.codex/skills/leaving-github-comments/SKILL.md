---
name: leaving-github-comments
description: Use before drafting or posting any GitHub comment on the user's behalf, on issues, PRs, discussions, or review threads, including comments posted while closing, reviewing, or resolving (e.g. `gh issue close --comment`, `gh pr review --body`).
---

# Leaving GitHub Comments

Prefix every agent-authored comment left on the user's behalf with this GitHub
note callout:

```md
> [!NOTE]  
> 🤖 full-model-name responding on behalf of Nico

Actual comment starts here.
```

Keep the two trailing spaces after `[!NOTE]`. Use the readable name the
harness or runtime info reports for the model that wrote the comment, even when
you don't recognize it. If the harness does not expose a model name, use the
harness name. Never guess or substitute another model's name.

Before posting, check the entire comment, including quoted text and
attachments, for secrets and private details.

Keep the attribution inside the note and the actual reply outside it. Do not
add a horizontal rule, Setext underline, heading, signature footer, or a second
attribution.

Add the note already in drafts you show the user before posting, so the
approved text is what gets posted.

Apply this format to top-level PR and issue comments, inline review comments,
replies to bots or reviewers, and written explanations used before resolving or
dismissing feedback. Do not add it to PR descriptions, issue bodies when
creating issues, commit messages, security alert dismissal comments, or text
the user explicitly asked to post verbatim without attribution.

Write the comment itself in a direct style:

- Write in the first person singular ("I fixed this"), never "we" or "our".
- Lead with the conclusion.
- Cite the relevant code, behavior, check, or reproduction.
- Keep it concise and avoid filler or status narration.
- Distinguish verified facts from judgment.

Preview the final Markdown before posting so quoting and blank lines render as
shown. After posting, verify that GitHub returned the comment or review URL.
Resolve a review thread only after its response was posted successfully.

## Waiting for answers

After posting a comment on an issue that asks someone a question, run
`issue-answers <issue-url>` if it is installed and you are in T3 Code. It wakes
this thread when someone replies, so don't poll, schedule a check, or ask the
user to tell you. Run `issue-answers --stop <issue-url>` once you need nothing
more from them. PRs have `watch_pull_request` instead.

## Replying to review threads

- Never start, create, submit, or leave a pending GitHub review when replying
  to an existing PR review thread.
- Do not use review-reply mutations that create draft review comments.
- A bot's thread you answer ends resolved, whether or not you are babysitting.
  Resolve it in the same step as the reply: `pull_request_respond` with
  `resolved: true` in T3 Code, otherwise the `resolveReviewThread` mutation,
  since the REST reply endpoint cannot resolve. Leave a human reviewer's
  thread open unless you fixed what they asked, and leave any thread open that
  needs the user's decision. The `babysit` skill has the remaining rules.
- After replying, verify that the PR has zero reviews with state `PENDING`.
- If an accidental pending review exists, delete it without submitting it after
  confirming it contains no unrelated user comments.
