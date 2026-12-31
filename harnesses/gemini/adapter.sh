# shellcheck shell=bash disable=SC2034   # read by common.sh's adapter
# Gemini CLI (deprecated in favor of Antigravity CLI, harnesses/agy).
# Its hooks are merged into settings.json by ./install, not linked.
PROMPT=-i          # its first prompt goes after -i, which stays interactive
INTERRUPT=Escape
# No APPROVE_ALWAYS: its "allow for this session" is not always the same
# digit (an untrusted folder leaves it out).
DENY=Escape        # "no, suggest changes": it waits for your next prompt
ICON=✦
COLOR='#4285F4'
