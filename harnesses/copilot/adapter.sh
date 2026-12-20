# shellcheck shell=bash disable=SC2034   # read by common.sh's adapter
# GitHub Copilot CLI.
PROMPT=-i         # its first prompt goes after -i
INTERRUPT=C-c     # it ignores Escape
APPROVE_ALWAYS=2  # its dialog: 1 yes, 2 yes for the session, 3 no; a digit picks
DENY=3            # not Escape, which it ignores
HOOK=hooks.json   # linked to HOOK_LINK
HOOK_LINK="$HOME/.copilot/hooks/agent-state.json"
ICON=c
COLOR='#8534F3'
