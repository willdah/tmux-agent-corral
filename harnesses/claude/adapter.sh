# shellcheck shell=bash disable=SC2034   # read by common.sh's adapter
# Claude Code. Its hooks are merged into settings.json by ./install, not linked.
PROMPT=--
INTERRUPT=Escape
APPROVE_ALWAYS=2   # its dialog: 1 yes, 2 yes and don't ask again, 3 no; a digit picks
DENY=Escape       # rejects, and it waits for your next prompt
ICON=✻
COLOR='#D97757'
