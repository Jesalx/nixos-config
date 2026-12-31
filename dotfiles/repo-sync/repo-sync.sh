#!/bin/sh
# Keeps the default branch of every repo in a directory in sync with its remote,
# without touching local work. Looks at DIR/* and, in plain folders, DIR/*/*, then
# at the repo this script is in.
#   repo-sync.sh DIR
#
# A checkout moves to the new commit only if it has no local work: in jj an empty,
# undescribed @ on the tip of trunk or untouched for 3 days, in git a clean default
# branch. One left behind is logged with the reason.
#
# Does nothing while ~/.config/repo-sync/paused exists (`task repo-sync:pause`).
# Leaves out the repos listed in ~/.config/repo-sync/skip, one absolute path per line,
# and logs the entries that match no repo.

# Nothing may prompt (nobody is there to answer) or hang on a dead link.
export GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=''
# Keeps `git status` from taking the index lock, which would fail a git command
# the user runs at the same moment.
export GIT_OPTIONAL_LOCKS=0
export GIT_CONFIG_COUNT=2
export GIT_CONFIG_KEY_0=http.lowSpeedLimit GIT_CONFIG_VALUE_0=1
export GIT_CONFIG_KEY_1=http.lowSpeedTime GIT_CONFIG_VALUE_1=30

is_repo() {
  [ -e "$1/.jj" ] || [ -e "$1/.git" ]
}

# Fetches only the default branch. A full `jj git fetch` abandons the commits of
# branches deleted on the remote, which can remove files from under local work.
sync_jj() {
  trunk="\"$branch\"@\"$remote\""
  # Checked before the fetch moves trunk: an @ on an older commit may have been put
  # there. That expires, or an @ that missed one move would stay behind for good.
  movable=$(jj log --no-graph -T '"x"' \
    -r "@ & (present($trunk)+ | committer_date(before:'3 days ago'))") || return
  jj git fetch --quiet --remote "exact:\"$remote\"" --branch "exact:\"$branch\"" || return
  idle=$(jj log --no-graph -T '"x"' \
    -r "@ & empty() & description(exact:'') & visible_heads() ~ ($trunk)+") || return
  local_commits=$(jj log --no-graph -T '"x"' -r "$trunk..@-") || return
  # Local commits are a branch of their own, which is normally behind.
  [ -z "$local_commits" ] || return 0
  behind=$(jj log --no-graph -T '"x"' -r "$trunk ~ ::@") || return
  [ -n "$behind" ] || return 0
  if [ -z "$idle" ]; then
    echo "behind $branch, not moved: local work"
  elif [ -z "$movable" ]; then
    echo "behind $branch, not moved: on an older commit, touched in the last 3 days"
  else
    # Not `jj new`: rebasing carries along an edit made since the check.
    jj rebase --quiet -s @ -o "$trunk" && echo "moved to $branch"
  fi
}

sync_git() {
  tracking=refs/remotes/$remote/$branch
  git fetch --quiet --no-recurse-submodules "$remote" "+refs/heads/$branch:$tracking" || return
  # Leave a default branch that is missing, current or has local commits.
  git show-ref --verify --quiet "refs/heads/$branch" || return 0
  git merge-base --is-ancestor "$tracking" "refs/heads/$branch" && return
  if ! git merge-base --is-ancestor "refs/heads/$branch" "$tracking"; then
    echo "behind $branch, not moved: local commits"
    return 0
  fi
  if [ "$(git symbolic-ref --quiet --short HEAD)" != "$branch" ]; then
    git fetch --quiet . "$tracking:refs/heads/$branch"
  elif [ -z "$(git status --porcelain)" ]; then
    git merge --quiet --ff-only "$tracking" && echo "moved to $branch"
  else
    echo "behind $branch, not moved: uncommitted changes"
  fi
}

sync_repo() {
  cd "$1" || return
  if [ -e .jj ]; then
    GIT_DIR=$(jj git root) || return
    export GIT_DIR
  fi
  # In a fork, trunk is upstream's.
  if git config remote.upstream.url >/dev/null; then
    remote=upstream
  elif git config remote.origin.url >/dev/null; then
    remote=origin
  else
    return 0
  fi
  ssh=$(git config core.sshCommand || echo ssh)
  export GIT_SSH_COMMAND="$ssh -o BatchMode=yes -o ConnectTimeout=10 -o ServerAliveInterval=10"
  head=$(git ls-remote --symref "$remote" HEAD) || return
  branch=$(printf '%s\n' "$head" | sed -n 's|^ref: refs/heads/\(.*\)[[:space:]]HEAD$|\1|p')
  # An empty remote has no default branch yet.
  [ -n "$branch" ] || return 0
  if [ -e .jj ]; then
    unset GIT_DIR
    sync_jj
  else
    sync_git
  fi
}

# Prints the path without symlinks, or unchanged if it is not a directory.
resolve() {
  (cd -P "$1" 2>/dev/null && pwd) || printf '%s\n' "$1"
}

root=${1:?usage: repo-sync.sh DIR}
[ -d "$root" ] || { echo "no such directory: $root" >&2; exit 1; }

if [ -e "$HOME/.config/repo-sync/paused" ]; then
  echo "$(date '+%Y-%m-%d %H:%M:%S') paused"
  exit 0
fi

nl='
'
skip_file=$HOME/.config/repo-sync/skip
skip=$nl matched=$nl
# -L: a dangling link must fail, not turn every entry off.
if [ -e "$skip_file" ] || [ -L "$skip_file" ]; then
  while read -r entry || [ -n "$entry" ]; do
    [ -n "$entry" ] || continue
    case $entry in
      \~/*) entry=$HOME/${entry#??} ;;
    esac
    skip=$skip$(resolve "$entry")$nl
  done <"$skip_file" || exit 1
fi

# ~/.config/repo-sync/repo-sync.sh is a link into the repo on macOS.
self=$(readlink -f "$0") || exit 1

checked=0 skipped=0 failed=0
for dir in "$root"/*/ "$root"/*/*/ "${self%/dotfiles/*}"; do
  dir=${dir%/}
  is_repo "$dir" || continue
  # Do not descend into repos.
  parent=${dir%/*}
  [ "$parent" != "$root" ] && is_repo "$parent" && continue
  real=$(resolve "$dir")
  case $skip in
    *"$nl$real$nl"*)
      matched=$matched$real$nl
      skipped=$((skipped + 1))
      continue
      ;;
  esac
  checked=$((checked + 1))
  if out=$(sync_repo "$dir" 2>&1); then
    [ -z "$out" ] || echo "${dir#"$root"/}: $out"
  else
    failed=$((failed + 1))
    echo "${dir#"$root"/}: FAILED: $out"
  fi
done
printf '%s' "${skip#"$nl"}" | while IFS= read -r entry; do
  case $matched in
    *"$nl$entry$nl"*) ;;
    *) echo "skip list: no repo to skip at $entry" ;;
  esac
done
# One dead remote must not mark the whole run as failed, so only report it.
echo "$(date '+%Y-%m-%d %H:%M:%S') checked $checked repos, $skipped skipped, $failed failed"
