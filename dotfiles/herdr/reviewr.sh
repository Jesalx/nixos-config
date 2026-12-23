#!/bin/sh
# Toggles reviewr, and closes it once comments are sent, which it has no setting
# for. reviewr calls $HERDR_BIN_PATH for herdr commands, and runs `agent focus`
# only after a successful send, so this script stands in for herdr and stops
# reviewr at that point.
if [ $# -gt 0 ]; then
  herdr "$@" || exit
  if [ "$1 $2" = "agent focus" ]; then
    kill "$PPID"
  fi
  exit
fi

panes=$(herdr pane list) || exit

open=$(printf '%s' "$panes" | jq -r '.result.panes[]
  | select(.tab_id == env.HERDR_TAB_ID and .label == "reviewr" and .pane_id != env.HERDR_PANE_ID)
  | .pane_id')
if [ -n "$open" ]; then
  for pane in $open; do
    herdr pane close "$pane"
  done
  exit
fi

# Review the first repo among the focused pane's folders, then the agents', then
# the other panes'. herdr starts this script in the focused shell's folder, which
# misses an agent that moved to another worktree.
dir=$(printf '%s' "$panes" | jq -r '[.result.panes[] | select(.workspace_id == env.HERDR_WORKSPACE_ID)]
  | sort_by(.pane_id != env.HERDR_ACTIVE_PANE_ID, .agent == null)[]
  | .foreground_cwd // empty, .cwd // empty' |
  while read -r d; do
    git -C "$d" rev-parse --show-toplevel >/dev/null 2>&1 && echo "$d" && break
  done)

cd "${dir:-.}" || exit
HERDR_BIN_PATH="$0" exec "$HOME/.local/state/herdr/plugins/persiyanov.reviewr/bin/herdr-reviewr"
