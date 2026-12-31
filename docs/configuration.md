# Configuration

[Back to the README](../README.md#docs)

Set any of these in your tmux.conf, before or after the `source-file` line: `agents.tmux` only fills in what you haven't set.

## Colours

A colour is `colourN` (0 to 255), `#rrggbb`, or one of the 16 names (`red`, `brightred`, …). A bare index from before 0.15.0 (`214`) gets its `colour` prefix when it's set before the `source-file` line; after it, write `colour214`.

| Option | Default | Colours |
|---|---|---|
| `@agent_c_input` | `colour214` | `▲` needs you |
| `@agent_c_running` | `colour110` | `●` working |
| `@agent_c_done` | `colour108` | `✓` finished |
| `@agent_c_text`, `@agent_c_dim` | `colour250`, `colour247` | panel text; use about `colour236`/`colour240` on a light theme |
| `@agent_c_border` | `colour238` | the panel's borders and group rules |
| `@agent_c_bg` | the terminal's | the panel's background |

`NO_COLOR=1` turns the panel's colours off.

## Panel

`set -g @agents_roots "~/Projects ~/work"` lists those folders' subfolders as places to [start an agent](new-agents.md) with `c`.

`set -g @agents_group on` starts the panel grouped (`g` toggles it): your groups first, then the other agents under their tmux session, the session with the most urgent agent first.

`@agents_groups` lists your groups, `|`-separated, in the order the panel shows them; a group with no agents still shows. `G` in the panel puts an agent in one, adding a new name at the end, and turns grouping on. On a group's heading, `n` renames the group, `x` removes it (its agents stay) and `c` starts a new agent in it. The list lives in tmux, so it goes when the tmux server does; to keep it, seed it before the `source-file` line: `set -g @agents_groups "review|feature|background"`. A group named like a tmux session shares its heading with that session's agents. An agent whose group is not in the list sits under its session and keeps its group.

`set -g @agents_hide_idle on` leaves idle agents out of the panel's list (`i` toggles it). They still count in the summary and the group headings, a session with nothing else goes (your own groups stay), and `agents --rows` still lists them all.

`prefix + a` opens the popup over the whole client. `set -g @agents_popup_width 90%` and `set -g @agents_popup_height 85%` give it another size: anything `display-popup -w`/`-h` takes, cells or a percentage. Like the [keys](faq.md), set these before the `source-file` line: they are read once, when the key is bound.

## Docked panel

`set -g @agents_dock_width 80` docks the panel 80 cells wide (default 64): a number of cells, not a percentage. Set it any time; the next dock takes it. The panel follows only into windows at least twice its width, so 160 columns at 80; once you drag it wider or narrower, it keeps the width you gave it.

## Status line click

With `set -g mouse on` and tmux 3.4 or newer, a click on the marks of `@agents_status` or `@agents_status_count` opens the panel popup, at the [popup's size](#panel). Both formats mark their text as a status range named `agents` (`#[range=user|agents]`), and `agents.tmux` binds `MouseDown1Status` to open the popup when `#{mouse_status_range}` is `agents`, and else do what tmux did before (select or switch to the window you clicked). It does this only when `MouseDown1Status` still has tmux's own binding: one of yours is left as it is; to add the click to it, test `#{==:#{mouse_status_range},agents}` the same way. On tmux 3.3 the marks show as before and a click on them does nothing new.

## Notifications

`@agents_notify` says how you hear that an agent needs you or finished while no client is looking at its pane:

- `tmux` (default): a message in every client looking elsewhere
- `os`: a desktop notification, through `osascript` or `notify-send`
- `off`
- a command of your own, run with the message (`▲ Fix login needs you`) and the agent's pane id (`%12`) as its two arguments

`@agents_notify_on` says which of the two tell you: `input` (needs you) and `done` (finished), the default `"input done"`. `input` alone keeps quiet when an agent finishes a turn; empty tells you of neither, as `off` does.

```tmux
set -g @agents_notify    ~/bin/agents-notify
set -g @agents_notify_on input
```

The pane id lets your command act on the agent. `~/.config/tmux/agents/src/agents --jump PANE follow` (your plugin path) jumps there as `prefix + N` does: it switches tmux's most recently used client to the pane, takes a docked panel along, and dims a finished agent; it works from outside tmux. A macOS sketch with [terminal-notifier](https://github.com/julienXX/terminal-notifier), whose click runs that jump (a sketch: the plugin's tests don't run terminal-notifier). The click may not get your `PATH`, which `agents` needs to find `tmux`, so the script passes it along:

```sh
#!/bin/sh
# ~/bin/agents-notify MESSAGE PANE
exec terminal-notifier -title agents -message "$1" \
  -execute "PATH='$PATH' '$HOME/.config/tmux/agents/src/agents' --jump '$2' follow"
```

## Launch profiles

What `c` offers to start is a list of profiles, one option each: `@agents_launch_<name>` holds a command, typed into the new window's shell as you'd type it. `claude`, `copilot`, `pi`, `codex` and `agy` (plus deprecated `gemini`) are there by default; add your own, wrappers included:

```tmux
set -g @agents_launch_yolo    "claude --dangerously-skip-permissions"
set -g @agents_launch_hr      "headroom wrap claude"
set -g @agents_launch_default hr   # listed first, and what agents-new takes without --agent
set -g @agents_launch_pi      ""   # empty hides one
```

A profile's harness is the first word of its command, before any flag, that names one (`headroom wrap claude` is Claude; so is `claude --model opus`, whose flags and arguments never count), which decides how its first prompt is passed (`-i` for Copilot, Antigravity and Gemini, else `--`). A command of no known harness still starts, with `-- PROMPT` after it. The list shows only profiles whose first word is on PATH, the default first, then the rest of its harness's, then the other harnesses', then those of none. Without `@agents_launch_default`, `claude` leads.

## tmux hooks

The hooks are registered at index `[40]` (`session-window-changed`, `client-session-changed`, `pane-focus-in`) and up (`pane-focus-in[41]` and `[42]`, `pane-focus-out[40]`), so they sit alongside your own. `agents.tmux` also turns on `focus-events`.
