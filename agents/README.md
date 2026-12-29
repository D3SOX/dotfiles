# Agents

Configuration for Codex, Claude Code, and T3 Code. Paths in this directory mirror `$HOME`.

## Launcher

`.local/bin/claude`, `codex`, and `t3code` are wrappers that start the real binaries in `/usr/bin` through `.local/bin/agent-run`. They take effect only while `~/.local/bin` comes before `/usr/bin` in `PATH`, which `zsh/.zshenv` sets up. The `.desktop` files in `.local/share/applications` launch T3 Code and the URL handlers through `agent-run` as well.

For each session, `agent-run`:

- creates a `TMPDIR` under `~/.cache/agent-tmp`, because `/tmp` is a small tmpfs, and holds a shared lock on it while the session runs;
- deletes session directories from earlier sessions whose lock has been released, making read-only contents writable first;
- sets `AGENT_RUN=1`, which makes `zsh/.zshenv` give non-interactive agent shells bash-like globbing and word splitting.

## Instructions and skills

`.codex/AGENTS.md` holds the global instructions. `.claude/CLAUDE.md` links to it, so Codex and Claude Code read the same file.

To tell agents on a machine that you're working remotely, run `mkdir -p ~/.config/agents && touch ~/.config/agents/remote` there. Delete the file when you're back.

Skills live in `.codex/skills`. Claude Code finds them through `.claude/skills`, which has one relative link per skill, so a new skill needs a link there too. The Crowdin skills are the exception: only `.claude/skills` in the OpenTubeX checkout links to them, which its worktrees use too, and Codex loads them only when you name one with `$`. The Crowdin MCP server is set in T3 Code for the OpenTubeX project and turned off, because its tool list adds about 6,000 tokens to every session. Turn it on there for work that needs it. `.agents/skills` holds skills installed from other repositories, recorded in `.agents/.skill-lock.json`. Update those from their source instead of editing them here.

`android-lab`, `apple-lab`, and `windows-lab` depend on the devices and VMs connected to the desktop. Leave them off other machines.

## Issue answers

After asking a question on a GitHub issue, agents run `.local/bin/issue-answers <issue-url>`. `issue-answers.timer` checks the watched issues every 5 minutes and messages the thread that asked when someone replies. Watches end when the agent stops them or after 60 days without a reply.

It sends messages with `t3 thread send`, which can fail after a T3 Code upgrade until the server restarts. Replies then arrive after the restart, and `journalctl --user -u issue-answers` shows the error.

To set it up on a machine that runs the T3 Code server, copy the script and the two units in `.config/systemd/user` to the same paths in `$HOME` and run `systemctl --user enable --now issue-answers.timer`.

## Context limit

`autoCompactWindow` in `.claude/settings.json` makes Claude Code compact a conversation at about 500,000 tokens. It compacts 33,000 tokens before the window is full, so the value is 533000.

## Cleanup jobs

Two user tmpfiles rules in `.config/user-tmpfiles.d` delete old agent files:

- `agent-tmp.conf` deletes session temp files in `~/.cache/agent-tmp` after 7 days without use.
- `agent-captures.conf` deletes screenshots and recordings in `~/Pictures/agent-captures` after 3 days without use.

systemd applies these rules only while the user cleanup timer is enabled. On a new machine, run this from this directory:

```sh
mkdir -p ~/.config/user-tmpfiles.d
cp .config/user-tmpfiles.d/*.conf ~/.config/user-tmpfiles.d/
systemd-tmpfiles --user --create
systemctl --user enable --now systemd-tmpfiles-clean.timer
```

`systemctl --user list-timers systemd-tmpfiles-clean.timer` shows the next run.

`.config/go/env` sets `GOFLAGS=-modcacherw`. Go otherwise writes its module cache read-only, and neither cleanup could delete it.
