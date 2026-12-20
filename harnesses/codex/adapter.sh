# shellcheck shell=bash disable=SC2034   # read by common.sh's adapter
# OpenAI Codex CLI. Its hooks are merged into hooks.json by ./install, not linked.
PROMPT=--          # its first prompt is its last argument
INTERRUPT=Escape
APPROVE_ALWAYS=a   # its dialog: y yes, a yes and don't ask again this session, n no; a letter picks
DENY=n             # "no, and tell Codex what to do differently": it waits for your next prompt
ICON=⬡
COLOR='#10A37F'
