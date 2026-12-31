# shellcheck shell=bash disable=SC2034   # read by common.sh's adapter
# Antigravity CLI (agy). Its hooks are merged into ~/.gemini/config/hooks.json
# by ./install, not linked.
PROMPT=-i          # its first prompt goes after -i (--prompt-interactive)
INTERRUPT=Escape
# No APPROVE_ALWAYS: the "always allow" digit varies by prompt type (and some
# prompts omit it).
DENY=Escape        # dismisses a permission prompt or ask_question dialog
ICON=Λ
COLOR='#3186FF'
