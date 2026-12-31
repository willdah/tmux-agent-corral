
<div align="center">

# tmux-agent-corral

*"Yeehaw!"* — You, soon

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![tmux 3.3+](https://img.shields.io/badge/tmux-3.3%2B-1bb91f.svg)](https://github.com/tmux/tmux)
[![Shell](https://img.shields.io/badge/shell-bash-4eaa25.svg)](#requirements)

[Features](#features) • [Install](#install) • [Use](#use) • [Docs](#docs)

</div>

<p align="center"><img src="https://github.com/user-attachments/assets/fcbc1755-7b13-4608-9c29-baec588c8435" alt="An agent in another tmux session stops on a permission prompt; the panel, grouped by session, approves it and jumps to a finished agent, then docks and follows across windows and sessions" width="880"></p>

Claude Code, Copilot CLI, Pi, Codex CLI and Antigravity CLI (`agy`) sessions (plus deprecated Gemini CLI), in any tmux session, window or pane, report their state to tmux. You see at a glance which agent needs you, which are working, and which have finished, then jump to it, approve it, message it or interrupt it from one panel.

## Features

- **Status line:** one mark per agent across all sessions, waiting first. `▲` (amber) needs you, `●` (blue) working, `✓` (green) finished and not yet looked at.
- **Window tabs:** each tab carries the marks of its own panes, so the window to go to is the one with the `▲`.
- **The panel:** every agent in one list, waiting ones first with the longest wait on top, and a live view of the selected pane or of its diff. Each row shows its repo's changes against HEAD (`+12-3`) and the agent's note, if it has one: why it waits, or a line you or a script set (`agent-state note`). When an agent opens a pull request, its row links it (`PR #64`): cmd-click, or whatever your terminal takes to follow a link. Open it as a popup, or dock it as a pane that follows you to every window.
- **Any harness:** the protocol is one script, so agents beyond the built-in five can join with a single hook line.

## Requirements

- tmux 3.3+ (tested on 3.7)
- [fzf](https://github.com/junegunn/fzf) 0.73+
- bash, git, jq, curl
- At least one of: [Claude Code](https://claude.com/claude-code), [Copilot CLI](https://github.com/github/copilot-cli), [Pi](https://www.npmjs.com/package/@earendil-works/pi-coding-agent), [Codex CLI](https://github.com/openai/codex), [Antigravity CLI (`agy`)](https://antigravity.google) (legacy [Gemini CLI](https://github.com/google-gemini/gemini-cli) is deprecated, still supported while installed). Any other harness can join; see [Scripting and other agents](docs/scripting.md).

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/willdah/tmux-agent-corral/main/install.sh | bash
```

Or from a clone:

```sh
git clone https://github.com/willdah/tmux-agent-corral.git && tmux-agent-corral/install.sh
```

Run the same command again to update.

> [!IMPORTANT]
> Restart any agents that are already running so they pick up the hooks.

The installer sets up the hooks for each agent it finds and adds a block to your tmux.conf. Pass `--no-tmux-conf` to add it yourself. [Install details](docs/install.md) shows the block and lists every file the installer touches.

Check the setup with `~/.config/tmux/agents/src/doctor`. Remove everything with `~/.config/tmux/agents/install.sh --remove`.

## Use

| Key | Action |
|-----|--------|
| `prefix + a` | agents panel as a full-screen popup ([size](docs/configuration.md#panel)); `↵` jumps to the agent and closes |
| `prefix + A` | toggle the docked panel: a full-height pane on the left that follows you to every window and session and keeps focus; `↵` shows the agent, the cursor stays in the panel |
| `prefix + N` | jump straight to the agent that needs you: the one waiting longest on you (`▲`), else the finished one (`✓`) waiting longest to be seen; with neither, a message says nobody needs you |
| click the status marks | the popup panel, with the mouse on and tmux 3.4+; a click anywhere else on the status line does what it always did |

`@agents_key`, `@agents_key_dock` and `@agents_key_next` change these keys; see the [FAQ](docs/faq.md).

Inside the panel:

| Key | Action |
|-----|--------|
| `↵` | jump to the agent (the popup closes; the docked panel keeps focus) |
| `y` | approve: sends Enter, and only to an agent that is waiting; it then shows as working |
| `Y` | always allow: picks the dialog's "yes, and don't ask again" (`2` to Claude and Copilot, `a` to Codex), only to an agent that is waiting; it reads working at once. Pi, Antigravity and Gemini have none, so the panel says so |
| `N` | deny: rejects the dialog (Escape to Claude, Antigravity and Gemini, `3` to Copilot, `n` to Codex), only to an agent that is waiting; it reads idle, as the agent then waits for your next prompt. Pi has none, so the panel says so |
| `m` | type a message to it, right in the panel (↵ sends, esc cancels); not to one waiting on you, where it would answer the question |
| `s` | stop: sends Escape (C-c to Copilot), and only to an agent that is working |
| `n` | give it a name, starting from the one it shows (empty resets to the agent's own title); on a heading, rename its group if it is one of yours (onto another of yours merges the two), else its tmux session |
| `G` | put it in a group of yours, by name: `tab` completes the name from your groups, which the key hints list while you type, then steps to the next one; a new name makes the group, an empty one takes the agent out. It turns grouping (`g`) on, where your groups come first; not in the docked panel's key hints, but works there |
| `x` | remove it: close its pane, once you answer `remove? [Y/n]` with y or ↵ (n or esc keeps it; one key, any other is ignored); the last pane takes its window, the last window its session. If the agent was in a git worktree that has no changes, no untracked or ignored files (a `.env`), no unpushed commits and no other pane in it, a second `[Y/n]` question removes the worktree too (its branch stays). On the heading of a group of yours, the same question removes the group: its agents stay, in no group |
| `c` | start a new agent in a window of its own: pick a folder, a worktree if it's a git repo, the session to add it to, the agent, and a first prompt or none (see [Start a new agent](docs/new-agents.md)). Grouped, on the heading of a group of yours or on an agent in one, the new agent starts in that group; not in the docked panel's key hints, but works there |
| `/` | filter the list; the action keys type while it's open, and `//` or `Esc` closes it |
| `i` | hide idle agents (`zᶻ`), or show them again; they still count in the summary and the group headings |
| `g` | group: your groups first (see `G`), in their order, then the other agents by tmux session (the session with the most urgent agent first), each heading counting its agents by state; not in the docked panel's key hints, but works there |
| `p` | toggle the live preview of the agent's screen |
| `d` | switch the preview between the agent's screen and its diff: what its repo has changed against HEAD, then the files git does not track yet |
| `r` | refresh |
| `j` / `k` | move down / up |
| `q` / `Esc` | hide the panel (`Esc` closes an open filter or field first) |

To move one of the letter keys, name its action: `set -g @agents_panel_key_interrupt X` (the actions are `approve`, `always`, `deny`, `message`, `interrupt`, `rename`, `regroup`, `kill`, `new`, `group`, `idle`, `preview`, `diff`, `close`, `reload`, `down` and `up`). `x` used to stop and `d` to remove; `set -g @agents_panel_key_interrupt x`, `set -g @agents_panel_key_kill d` and `set -g @agents_panel_key_diff D` bring that back. The keys box at the foot of the panel follows; it shows the hints a line per group: the selected agent, the agents, the panel. A hint the selected row can't take is dimmed: `y`, `Y` and `N` light up on a waiting agent, `s` on a working one. An empty value unbinds one. `↵`, `Esc` and the arrows stay as they are.

The panel refreshes the moment an agent changes state, and every 10 seconds to keep the ages and the diff stats current. An agent that starts to wait on you, or finishes, while the panel is open has its row swept once in its state's colour, so you see which one it was. `y`, `Y`, `N` and `s` change their row at once, where it is; it moves to its place in the order when you stop pressing keys for a second. Visiting a finished agent's pane turns its `✓` into a quiet idle `zᶻ`. A `▲` stays until the agent gets its answer.

The docked panel moves into whichever window you switch to. Each window's layout is saved when the panel arrives and restored when it leaves, so your layouts never drift. It stays put in a zoomed window, or one narrower than twice its width (128 columns for the default 64, which `@agents_dock_width` changes), and catches up on the next switch.

## Docs

| Page | What's in it |
|---|---|
| [Install details](docs/install.md) | What the installer changes, the tmux.conf block, `doctor`, uninstall |
| [Start a new agent](docs/new-agents.md) | The five steps `c` asks, and where worktrees go |
| [Configuration](docs/configuration.md) | Colours, folders for `c`, grouping, the dock's width, the status click, notifications, launch profiles, tmux hooks |
| [Scripting and other agents](docs/scripting.md) | The `agent-state` protocol, `wait`, `prompt`, `agents-new`, `agents --rows` |
| [Known limits](docs/known-limits.md) | What the hooks can't see |
| [FAQ](docs/faq.md) | Missing agents, stuck marks, SSH, rebinding the keys |
| [Development](docs/development.md) | Smoke test and re-recording the demo GIF |
