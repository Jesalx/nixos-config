#!/bin/sh

input=$(cat)

# Formats epoch seconds as a short clock time, e.g. 3:45pm or 3pm.
clock_time() {
    { date -d @"$1" "+%-I:%M%p" 2>/dev/null || date -r "$1" "+%-I:%M%p" 2>/dev/null; } |
        tr '[:upper:]' '[:lower:]' | sed 's/:00\([ap]m\)/\1/'
}

eval "$(echo "$input" | jq -r '
  @sh "cwd=\(.cwd // empty)",
  @sh "model=\(.model.display_name // empty)",
  @sh "model_id=\(.model.id // empty)",
  @sh "effort=\(.effort.level // empty | if . == "medium" then "med" else . end)",
  @sh "ctx_pct=\(.context_window.used_percentage // empty | round)",
  @sh "five_hr_pct=\(.rate_limits.five_hour.used_percentage // empty | round)",
  @sh "resets_at=\(.rate_limits.five_hour.resets_at // empty)",
  @sh "cache_warm=\(.prompt_cache | select(.caching_observed) | .warm)",
  @sh "cache_expires_at=\(.prompt_cache.expires_at // empty)",
  @sh "recache_k=\(.prompt_cache.recache_tokens_if_cold // empty | . / 1000 | round)"
')"

work_dir="${cwd:-$(pwd)}"
# In a secondary jj workspace, show project:workspace/path like the shell prompt
# ([custom.jj_project] in dotfiles/starship/starship.toml), so change both.
dir_name=$(
    cd "$work_dir" 2>/dev/null &&
        main=$(jj workspace root --name default --ignore-working-copy 2>/dev/null) &&
        root=$(jj root --ignore-working-copy) &&
        [ "$main" != "$root" ] &&
        [ "$(git rev-parse --show-toplevel 2>/dev/null)" = "$root" ] &&
        printf '%s:%s/%s' "$(basename "$main")" "$(basename "$root")" "$(git rev-parse --show-prefix)"
)
dir_name=${dir_name%/}
printf "\033[1;34m%s\033[0m" "${dir_name:-$(basename "$work_dir")}"

if git -C "$work_dir" rev-parse --git-dir > /dev/null 2>&1; then
    staged=0 modified=0 untracked=0
    while IFS= read -r line; do
        case "$line" in
            [MADRC]" "*)  staged=$((staged + 1)) ;;
            " "[MADRC]*)  modified=$((modified + 1)) ;;
            "?"*)         untracked=$((untracked + 1)) ;;
        esac
        case "$line" in
            [MADRC][MADRC]*) modified=$((modified + 1)) ;;
        esac
    done <<EOF
$(git -C "$work_dir" status --porcelain 2>/dev/null)
EOF

    parts=""
    [ "$staged" -gt 0 ]    && parts="${parts}${staged}+ "
    [ "$modified" -gt 0 ]  && parts="${parts}${modified}~ "
    [ "$untracked" -gt 0 ] && parts="${parts}${untracked}? "
    if [ -n "$parts" ]; then
        printf " \033[0;90m[%s]\033[0m" "${parts% }"
    fi
fi

[ -n "$model" ] && printf " \033[0;36m%s\033[0m" "$model"
[ -n "$effort" ] && printf " \033[0;36m(%s)\033[0m" "$effort"

# Verification program, e.g. CVP from "CVP: Defense Access". The input omits it, so
# read Claude Code's undocumented cache. If that changes, no label shows.
org=$(jq -r .oauthAccount.organizationUuid ~/.claude.json 2>/dev/null)
# shellcheck disable=SC2154 # assigned by the eval above
badge=$(jq -rs --arg id "$model_id" '
  max_by(.fetchedAt).catalog.config.models[] | select(.id == $id) | .program_badge.message // empty
' ~/.claude/cache/model-catalog/"$org"-*-cc.badges.json 2>/dev/null)
[ -n "$badge" ] && printf " \033[0;90m%s\033[0m" "${badge%%:*}"

[ -n "$ctx_pct" ] && printf " \033[0;33mctx: %s%%\033[0m" "$ctx_pct"

if [ -n "$five_hr_pct" ]; then
    reset_str=""
    if [ -n "$resets_at" ] && [ "$resets_at" -gt 0 ] 2>/dev/null; then
        reset_time=$(clock_time "$resets_at")
        [ -n "$reset_time" ] && reset_str=$(printf " (%s)" "$reset_time")
    fi
    printf " \033[0;35m5h: %s%%%s\033[0m" "$five_hr_pct" "$reset_str"
fi

# Prompt cache: ● warm until the given time, ○ cold with the tokens to re-cache.
# shellcheck disable=SC2154 # assigned by the eval above
case "$cache_warm" in
    true)  printf " \033[0;32m● %s\033[0m" "$(clock_time "$cache_expires_at")" ;;
    false) printf " \033[0;31m○%s\033[0m" "${recache_k:+ ${recache_k}k}" ;;
esac

printf "\n"
