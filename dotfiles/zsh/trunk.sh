#!/bin/sh
# Tracks how far a checkout is behind its remote's default branch.
#   trunk.sh fetch   refresh in the background, at most every 15 minutes per repo
#   trunk.sh status  print the number of commits behind, or nothing if current. A
#                    "?" means the last successful fetch is over an hour old.
#
# The branch goes to a private ref because moving origin/* or running
# `jj git fetch` changes jj state behind your back: it adds an operation for
# `jj undo` to hit and can abandon commits under @.
ref=refs/prefetch/trunk

# Refuse bare repos found by discovery: a clone can track one, config included.
git_dir=$(git -c safe.bareRepository=explicit rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || exit 0
tried=$git_dir/trunk-prefetch-tried
ok=$git_dir/trunk-prefetch-ok

# True if file $1 was modified less than $2 minutes ago.
newer_than() {
  [ -n "$(find "$1" -mmin "-$2" 2>/dev/null)" ]
}

case $1 in
fetch)
  newer_than "$tried" 15 && exit
  # In a fork, trunk is upstream's.
  if git config remote.upstream.url >/dev/null; then
    remote=upstream
  elif git config remote.origin.url >/dev/null; then
    remote=origin
  else
    exit 0
  fi
  touch "$tried"
  ssh=${GIT_SSH_COMMAND:-$(git config core.sshCommand || echo ssh)}
  # Nothing may prompt (there is no terminal to answer on) or hang on a dead link.
  (
    GIT_TERMINAL_PROMPT=0 GIT_ASKPASS='' \
      GIT_SSH_COMMAND="$ssh -o BatchMode=yes -o ConnectTimeout=10 -o ServerAliveInterval=10" \
      git -c http.lowSpeedLimit=1 -c http.lowSpeedTime=30 \
      fetch --quiet --no-tags --no-write-fetch-head --no-auto-maintenance \
      --no-recurse-submodules --refmap= "$remote" "+HEAD:$ref" &&
      touch "$ok"
  ) </dev/null >/dev/null 2>&1 &
  ;;
status)
  [ -e "$tried" ] || exit 0
  # In jj repos git's HEAD is only the first parent of @, so ask jj for all of them.
  [ -d "$(git rev-parse --show-toplevel 2>/dev/null)/.jj" ] &&
    heads=$(jj log --ignore-working-copy --no-graph --color never -r '@- ~ root()' -T 'commit_id ++ " "' 2>/dev/null) ||
    heads=HEAD
  # shellcheck disable=SC2086 # one argument per commit
  behind=$(git rev-list --count "$ref" --not $heads 2>/dev/null)
  [ "$behind" = 0 ] && behind=
  newer_than "$ok" 60 || behind="$behind?"
  printf '%s' "$behind"
  ;;
*)
  echo "usage: trunk.sh fetch|status" >&2
  exit 2
  ;;
esac
