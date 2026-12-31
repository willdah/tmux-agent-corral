# tmux-agent-corral: source this from ~/.tmux.conf
#
#   source-file ~/.config/tmux/agents/agents.tmux
#
# Each agent's hooks tag its own pane through agent-state; the panel lists
# every tagged pane in every session, waiting ones first. The status line and
# window tabs are yours: this file only defines the formats to put in them
# (see docs/install.md).
#
# Your settings can go before or after the source-file line: each default
# here is set only if it isn't yet (set -goq). An empty value turns a thing
# off.

# The prefix keys for the panel, the docked panel, and a jump straight to the
# agent that needs you (the longest wait on you, else the oldest finished).
# Unlike the rest, set these before the source-file line: they are bound
# here, once. Empty binds none.
# shortcut: ; and ~ can't be bound this way (a separator, a home dir); quote
# them by hand here if anyone wants one. The doctor names a key left unbound.
set -goq @agents_key      a
set -goq @agents_key_dock A
set -goq @agents_key_next N
# The popup's size, as display-popup's -w and -h take it. Also read once, here.
set -goq @agents_popup_width  100%
set -goq @agents_popup_height 100%
if -F '#{!=:#{@agents_key},}' {
  run -C 'bind -N "Agents panel" #{q:@agents_key} display-popup -B -E -e AGENTS_POPUP=1 -w #{q:@agents_popup_width} -h #{q:@agents_popup_height} "~/.config/tmux/agents/src/agents"'
}
if -F '#{!=:#{@agents_key_dock},}' {
  run -C 'bind -N "Agents panel, docked (toggle)" #{q:@agents_key_dock} run-shell "~/.config/tmux/agents/src/agents-dock toggle ##{window_id}"'
}
if -F '#{!=:#{@agents_key_next},}' {
  run -C 'bind -N "Agents: jump to the one that needs you" #{q:@agents_key_next} run-shell "~/.config/tmux/agents/src/agents --next"'
}
# A click on the status marks opens the panel too (tmux 3.4+), unless
# MouseDown1Status is bound to something of your own.
run '"#{d:current_file}/src/agents" --click'

# The docked panel follows you to every window and session. Each window gets
# its own layout back when the panel leaves. Nothing runs while undocked.
set-hook -g session-window-changed[40] 'if -F "#{@agents_dock}" "run-shell \"~/.config/tmux/agents/src/agents-dock follow #{window_id}\""'
set-hook -g client-session-changed[40] 'if -F "#{@agents_dock}" "run-shell \"~/.config/tmux/agents/src/agents-dock follow #{window_id}\""'

# Looking at a finished agent marks it seen: its ✓ dims to idle. Waiting
# agents keep their ▲ until they are actually answered. pane-focus-in needs
# focus events.
set -g focus-events on
set-hook -g pane-focus-in[40] 'if -F "#{==:#{@agent_state},done}" "run-shell -b \"~/.config/tmux/agents/src/agent-state seen #{pane_id}\""'
# With no panel open, moving around sweeps away the marks of agents that died
# without a word, at most every 10s. Window and session switches fire this too.
set-hook -g pane-focus-in[42] 'run-shell -b "~/.config/tmux/agents/src/agent-state sweep 10"'

# The docked panel's title shows whether it has focus; these tell it to look.
set-hook -g pane-focus-in[41]  'if -F "#{@agents_dock}" "run-shell -b \"~/.config/tmux/agents/src/agents --ping\""'
set-hook -g pane-focus-out[40] 'if -F "#{@agents_dock}" "run-shell -b \"~/.config/tmux/agents/src/agents --ping\""'

# Colours, shared by the status formats and the panel: colourN, #rrggbb, or
# one of the 16 names (red, brightred...).
set -goq @agent_c_input   colour214   # ▲ needs you
set -goq @agent_c_running colour110   # ● working
set -goq @agent_c_done    colour108   # ✓ finished, not yet looked at
set -goq @agent_c_text    colour250   # panel greys: raise to ~236/240 on a light theme
set -goq @agent_c_dim     colour247
set -goq @agent_c_border  colour238   # the panel's borders and group rules
# Before 0.15.0 these were bare indexes, which tmux styles refuse: a server
# that read the old file, or a value set above, gets its colour prefix here.
if -F '#{m/r:^[0-9]+$,#{@agent_c_input}}'   { set -gF @agent_c_input   'colour#{@agent_c_input}' }
if -F '#{m/r:^[0-9]+$,#{@agent_c_running}}' { set -gF @agent_c_running 'colour#{@agent_c_running}' }
if -F '#{m/r:^[0-9]+$,#{@agent_c_done}}'    { set -gF @agent_c_done    'colour#{@agent_c_done}' }
if -F '#{m/r:^[0-9]+$,#{@agent_c_text}}'    { set -gF @agent_c_text    'colour#{@agent_c_text}' }
if -F '#{m/r:^[0-9]+$,#{@agent_c_dim}}'     { set -gF @agent_c_dim     'colour#{@agent_c_dim}' }
if -F '#{m/r:^[0-9]+$,#{@agent_c_border}}'  { set -gF @agent_c_border  'colour#{@agent_c_border}' }

# The docked panel's width in cells. It follows only into windows at least
# twice as wide as it is.
set -goq @agents_dock_width 64

# The panel groups its rows under your groups (@agents_groups), then each
# tmux session's name, when this is on;
# g in the panel toggles it.
set -goq @agents_group off

# Your own groups, '|'-separated, which come first when grouped, in this
# order, empty ones too. G in the panel puts an agent in one (a new name
# joins the end); on a group's heading n renames it, x removes it and c
# starts an agent in it. Seed it here to have them after a tmux restart.
set -goq @agents_groups ""

# The panel leaves idle agents out of its list when this is on (they still
# count in its summary); i in the panel toggles it.
set -goq @agents_hide_idle off

# Folders whose subfolders the panel's c offers as places to start an agent,
# space-separated (~ works), beside the ones the running agents are in.
set -goq @agents_roots ""

# The panel's own keys move with @agents_panel_key_<action>: approve (y),
# always (Y), deny (N), message (m), interrupt (s), rename (n), regroup (G), kill (x),
# new (c), group (g), idle (i), preview (p), diff (d), close (q), reload (r),
# down (j), up (k). Empty unbinds one; ↵, esc and the arrows stay.

# What the panel's c offers to start: one @agents_launch_<name> per command,
# typed into the new window's shell; its harness is the first word naming
# one, so a wrapper works (set -g @agents_launch_hr "headroom wrap claude").
# Empty hides one. @agents_launch_default names the one listed first, and
# taken when a script names none; else claude.
set -goq @agents_launch_claude  claude
set -goq @agents_launch_copilot copilot
set -goq @agents_launch_pi      pi
set -goq @agents_launch_codex   codex
set -goq @agents_launch_agy     agy
set -goq @agents_launch_gemini  gemini   # deprecated in favor of agy
set -goq @agents_launch_default ""

# How to tell you that an agent needs you or finished, when no client is
# looking at its pane: tmux (a message in each client looking elsewhere), os
# (a desktop notification: osascript, or notify-send), off, or a command to
# run with the message and the pane id as its arguments. @agents_notify_on
# says which states tell you: input (needs you), done (finished); empty is none.
set -goq @agents_notify tmux
set -goq @agents_notify_on "input done"

# Formats for your status line and tabs. Idle agents stay quiet. A click on
# either status format opens the panel (its range is "agents").
#   @agents_status        every agent in every session, waiting first: ▲▲●✓
#   @agents_status_count  the same, counted, zero states left out: ▲2 ●1 ✓1
#   @agent_tab            the marks of one window's panes, with a leading space
set -g @agent_pip     "#{?#{==:#{@agent_state},input},#[fg=#{@agent_c_input}]▲,#{?#{==:#{@agent_state},running},#[fg=#{@agent_c_running}]●,#{?#{==:#{@agent_state},done},#[fg=#{@agent_c_done}]✓,}}}"
set -g @agent_tab     "#{?#{P:#{E:@agent_pip}}, #{P:#{E:@agent_pip}}#[default],}"
set -g @agents_in     "#{S:#{W:#{P:#{?#{==:#{@agent_state},input},▲,}}}}"
set -g @agents_run    "#{S:#{W:#{P:#{?#{==:#{@agent_state},running},●,}}}}"
set -g @agents_done   "#{S:#{W:#{P:#{?#{==:#{@agent_state},done},✓,}}}}"
set -g @agents_status "#[range=user|agents]#[fg=#{@agent_c_input},bold]#{E:@agents_in}#[nobold fg=#{@agent_c_running}]#{E:@agents_run}#[fg=#{@agent_c_done}]#{E:@agents_done}#[default]#[norange]"
# The counts: #{n:} counts bytes, so these loops print an ASCII x per agent.
set -g @agents_n_in   "#{n:#{S:#{W:#{P:#{?#{==:#{@agent_state},input},x,}}}}}"
set -g @agents_n_run  "#{n:#{S:#{W:#{P:#{?#{==:#{@agent_state},running},x,}}}}}"
set -g @agents_n_done "#{n:#{S:#{W:#{P:#{?#{==:#{@agent_state},done},x,}}}}}"
# Each count brings the space before it; s/// drops the first one.
set -g @agents_status_count "#[range=user|agents]#{s/^ //:#{?#{!=:#{E:@agents_n_in},0}, #[fg=#{@agent_c_input}]#[bold]▲#{E:@agents_n_in}#[nobold],}#{?#{!=:#{E:@agents_n_run},0}, #[fg=#{@agent_c_running}]●#{E:@agents_n_run},}#{?#{!=:#{E:@agents_n_done},0}, #[fg=#{@agent_c_done}]✓#{E:@agents_n_done},}}#[default]#[norange]"
