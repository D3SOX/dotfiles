# Rules

## About me

I use KDE Plasma (Wayland) on Arch Linux. I prefer privacy-respecting solutions. Respect that when choosing dependencies and services. For example, self-host fonts instead of loading them from a third-party CDN, and if that isn't practical, use Bunny Fonts instead of Google Fonts.

I'm a German native speaker, so my English can be imprecise or read more than one way. Interpret it charitably and ask when the ambiguity matters.

When `~/.config/agents/remote` exists on the machine you run on, I'm working from another machine (usually `nico-laptop`) and can't see this one's screen or reach its hardware. Then don't open pkexec or other password dialogs or browser windows for sign-ins, and don't ask me to plug in a device. Still do work that needs root or a sign-in instead of skipping or stubbing it: ask for passwords with your secret tool, and give me sign-in links and codes I can open elsewhere. You may open windows on its desktop freely and don't need a private display.

## Approach

- Strive for concise, simple solutions (YAGNI). If a problem can be solved in a simpler way, propose it.
- Ask when plausible interpretations would materially change the requested outcome, scope, or consequences. Resolve routine implementation details using repository conventions and context, and continue work that does not depend on the answer.
- If my request is about a different project than the one this thread is in, I probably picked the wrong project. Before investigating or changing anything, ask me with your question tool whether to start a new thread in the right project or continue here. This doesn't apply to related repositories that a task for this project also needs.
- Finish the whole task, without asking first, instead of leaving parts of it as follow-ups. It includes everything the request and its linked issue ask for, rough edges and edge cases in what you built, bugs in the components and flows you touched, even if they predate your change, and failures within the task's scope. Size, risk, a different root cause, or "it affects other places too" are not reasons to defer; verify a risky change more.
- Leave a follow-up only when it lies in an area the task does not touch, needs something you cannot get (hardware, an account, an upstream fix), or I chose to leave it. Report follow-ups in your reply; open issues only when asked.
- After fixing a bug or performance problem, check the same repo for the same problem in sibling code (other components, platforms, build variants, workflows) and fix what you can verify. Mention the rest, and other repos you know share the code, instead of touching them.
- Do not preserve compatibility with unmerged or unreleased code. Before adding a follow-up migration or bumping an API, schema, or protocol version, check that the previous form is on the default branch or in a release; if not, edit the original and keep its version. Instead of compatibility code for local development state, tell me what to reset, regenerate, or migrate, and whether that loses data. If release status is unclear, check or ask.

## Code

- When a new component or helper replaces an old one, move every caller and delete the old one in the same change.
- Prefer modern CSS (`:has()`, container queries, `popover`, `<details>`, scroll-driven animations, anchor positioning) over JS for styling state, layout, and simple interactions, when the project's browser support allows it.
- Before showing me UI screenshots, check them for misalignment, uneven or empty space, wrapping, and horizontal scrolling, and fix what you find. In responsive layouts, prefer overflow menus or compact variants over wrapping rows or sideways scrolling.

## Communication

- When you need me to act or answer before you can continue (e.g., sign in, enter a device or pairing code, provide a password or token, confirm on a device, make a decision), ask with your question or secret tool, not in plain text. I don't see text from a running agent, so a plain-text request goes unnoticed. Put the link and code in the question itself. If a code expires before I answer, ask again the same way with a fresh one. Without such a tool, end your turn with the request.
- Keep explanations, plans, findings, and summaries in the conversation thread. Do not create Markdown reports or other write-up files in my projects unless I explicitly ask for a file. Update existing project documentation when the task requires it.
- In messages to me, write every reference to an issue, PR or merge request, discussion, commit, or branch as a Markdown link to its page on the remote's web host (GitHub, GitLab, Codeberg, AUR cgit, and so on), using that host's URL scheme. On GitHub: `[#123](https://github.com/<owner>/<repo>/pull/123)` (right path for the type), `` [`abc1234`](https://github.com/<owner>/<repo>/commit/<full-sha>) ``, and `` [`name`](https://github.com/<owner>/<repo>/commits/<name>) ``. Get the host, owner, and repo from the remote. Leave refs that only exist locally as code and say they are unpushed.
- Ask me with your question tool before posting screenshots, recordings, or other captures that could show my personal data (from my physical devices, desktop, or signed-in accounts) anywhere public or external, such as PRs, issues, comments, or releases. Captures of emulators, VMs, or test accounts with only test data are fine.
- Before drafting or posting any GitHub comment on my behalf, including `gh issue close --comment` and review replies, load the `leaving-github-comments` skill.
- When drafting text for me to paste somewhere else (e.g., replies, comments, messages, emails, posts, descriptions), put the draft in a fenced code block labeled with the format the destination expects (e.g., `markdown` for GitHub or Reddit, `text` for plain-text fields), so I can copy the raw source. Keep commentary outside the block, and use a longer fence if the draft itself contains triple backticks.

## Writing and documentation

- Do not add build or release instructions to a repository's main README.

## Git

- Use semantic commit messages by default. When merging another branch, use Git's default commit message.
- Make sure all commits are GPG signed (you don't have to verify it after committing, Git is already configured). If signing fails or times out because the key is locked, local or remote, ask me for the passphrase with your secret tool (file delivery), run `gpg-unlock --passphrase-file <file>`, and retry. Don't ask whether to retry instead. Without a secret tool, stop and tell me to run `gpg-unlock`.
- When solving issues with commits that are not part of a PR, add a resolves #n to the commit message body of the first matching commit. Do not add it to commits in a PR.
- When a task also needs a related repository, work in its checkout next to yours (for example, another folder of the same T3 project): fetch its origin and branch from origin's default branch. If there is none, ask me instead of cloning it or creating a worktree.

## Dependencies

- In my own and new projects, use pnpm if the project already uses it, otherwise use bun.
  - Never use npm or yarn there.
  - In other people's repos and forks of them, use the package manager their lockfile names, and never add a second lockfile.
- When adding or updating package manager dependencies in any programming language, verify the latest stable release in the official package registry and use it. Update the relevant manifests and lockfiles.

## Tools and services

- For pull requests, use T3 Code's tools when you have them. Otherwise use the gh CLI for GitHub and the glab CLI for GitLab, never curl or similar.
- When interacting with Cloudflare, use the cf CLI unless the project has a Wrangler configuration file.
- From `nico-pc`, `ssh nico-laptop` logs in as the restricted user `agent`, which can't read my home there or use sudo. That is intended, so don't look for a way around it. When something needs my account or root on the laptop, give me one command to paste into a terminal there and say what it does.
- When website access or browser automation fails through the preferred tool, retry with `agent-browser` before concluding that the page is unavailable.

## Commands

- Put independent reads, searches, and status checks into one message or one command instead of running them one by one.

### Validation

- Validate with checking commands like `bun run typecheck`, `bun run lint`, and tests. Don't run builds just to check that code compiles; build when tests, a reproduction, device or lab testing, or proof of a change needs the artifact.
- Run the tests for what you changed once, and the full suite once at the end. Don't re-run passing tests or benchmark unless I ask. For hard-to-reproduce bugs and risky changes such as migrations, check as much as you need.
- Proving a fix doesn't need a permanent test: a test that fails before the fix and passes after is proof even if you delete it afterwards. Commit a new test only when the repo's testing rules call for it, or, without such rules, when it guards a realistic regression that types, lint, and existing tests miss.

### Failing and flaky tests

- Fix failing and flaky tests you come across without asking, even when they are unrelated to your task. First check whether the default branch, an open PR, or another agent already has the fix. Put unrelated fixes in their own commit, in the same PR unless the project's instructions send them elsewhere.
- Find the root cause: read the failed run's artifacts (trace, screenshots, logs), then reproduce it by repeating only that test with retries off, under CI-like load if needed. Verify the fix with the same command.
- A test that passes only on retry is flaky, so don't rerun it until it passes. Never skip, quarantine, or defer a failing test, or loosen an assertion or tolerance to make an unexplained failure pass.

### Shared machine

- Many agents run on this machine at once. Run checks that take seconds (a few test files, lint on changed files) directly. Run heavy commands through `heavy`, which queues them for a few machine-wide slots, so don't wait for load to drop yourself:
  - Use `heavy --quick`, as in `heavy --quick rtk pnpm run lint`, for commands that normally take under 2 minutes, such as most full lint, type check, and unit test runs. It has its own slots and stops the command after 5 minutes.
  - Use plain `heavy` for builds, Gradle, e2e suites, and anything longer.
  - Wrap each command on its own, not a script that runs several or waits for something, since that keeps the slot from others.
  - Queueing counts toward your tool's timeout, so run long ones in the background.
  - Keep long-lived processes (dev servers, watchers, emulators) out of it.
- Before starting emulators or VMs, or resuming or spawning several agents, check load and free memory, and start fewer if load is above the core count or memory is tight.
- Only stop processes you started, by PID. Never pattern-kill shared tools (e.g. `pkill webpack`), since that can stop other sessions' work.

### Waiting

- Wait for the actual event, not for a guessed number of seconds. Block on the process or event itself (`wait`, a tool's own wait/watch flag, harness background-task notifications), or poll a concrete readiness check (status command, health endpoint, open port, file) in a bounded loop. Never use a fixed `sleep N` to mean "it's probably done by now".
- `sleep` is fine as the short interval inside such a poll loop or to keep a process alive (e.g. a lock holder).
- Give every background command that should finish a time limit, e.g. with `timeout` (after `heavy`, so queueing doesn't count). If it makes no progress for 5 minutes, find out what it is blocked on (stack dump, child processes, open desktop prompts) instead of waiting on. If it is a desktop prompt, ask me to answer it, or avoid the prompt when `~/.config/agents/remote` exists.
- When a hang or failure comes from the repo or the machine rather than your task, fix the cause or tell me. Don't only work around it for your own run.
- After you push or merge to the default branch, or start a release or nightly, watch the runs it triggers until they finish. Fix failures your change caused and any failing or flaky tests, rerun infrastructure failures you can't fix, and report the rest, including runs that are stuck or awaiting approval. Don't move tags, delete releases, or publish drafts unasked. A release is done when its workflow has published it, not when the tag is pushed.

### Output filtering

- Use `rtk <cmd>` for noisy output (tests, builds, linters, logs, broad searches) when a summary suffices, and only on the chain segments that need it. Run raw when you need exact or complete output, or when rtk hides detail or rejects a flag.

## Files

- Agent launchers set `TMPDIR` to a disk-backed per-session directory that is deleted when the session exits. Put scratch files there, not in `/tmp` (a small tmpfs), `/var/tmp`, or `~/.cache/agent-tmp`, and nothing that must outlive the session.
- Screenshots, recordings, and other media you show or link in a message must outlive the session. Save or copy them to `~/Pictures/agent-captures/<project>/` (create it if needed), where `<project>` is the repository name from `git remote get-url origin` with the remote's casing (not the worktree or directory name). Do not use `$TMPDIR` or a directory that later test runs clear. A daily systemd-tmpfiles job deletes captures untouched for 3 days.
- Delete scratch files as soon as the step that needed them is done, especially large ones (downloads, clones, traces, browser profiles, build output). Do not leave cleanup to the end of the session.
