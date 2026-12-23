#!/bin/sh
# Picks a project directory without a workspace and creates one for it in the
# background. A directory counts as open when a workspace is labelled with its
# basename. It does not switch to the workspace, because herdr applies focus
# requests from scripts to every attached terminal.
script=$(readlink -f "$0") || exit
workspaces=$(herdr workspace list) || exit

set -- "${script%/dotfiles/*}"
for project in "$HOME"/Developer/*/; do
  [ -d "$project" ] && set -- "$@" "$project"
done

dir=$(printf '%s' "$workspaces" | jq -r '[.result.workspaces[].label] as $open
  | $ARGS.positional[] | rtrimstr("/") | select(split("/")[-1] | IN($open[]) | not)
  ' --args "$@" |
  fzf --delimiter=/ --with-nth=-1 --reverse --prompt='open project> ') || exit

herdr workspace create --cwd "$dir" --label "${dir##*/}" --no-focus >/dev/null
