# shellcheck shell=bash disable=SC2034   # read by common.sh's adapter
# Pi.
PROMPT=--
INTERRUPT=Escape
# No APPROVE_ALWAYS or DENY: its prompts are its extensions', each its own.
HOOK=extension.ts   # linked to HOOK_LINK
HOOK_LINK="$HOME/.pi/agent/extensions/agent-state.ts"
ICON=π
COLOR='#5B9BC8'
