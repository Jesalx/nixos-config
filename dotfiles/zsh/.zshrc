# Shared zsh config - single source of truth across machines.
#
# This file is symlinked to ~/.zshrc on non-nix machines and sourced by Home
# Manager on nixos (see modules/home/cli/zsh.nix). As with nvim, this
# repo file is the single source of truth; the one difference is that Home
# Manager owns ~/.zshrc, so it sources this file rather than symlinking it.
# Plugins are managed here (git clone), not by Home Manager or Homebrew, so the
# interactive setup is identical everywhere. Keep it portable: guard anything
# machine-specific with a feature/command/file check.

# ---------------------------------------------------------------------------
# PATH
# ---------------------------------------------------------------------------
# Homebrew (macOS): only if not already on PATH (login shells do this in
# ~/.zprofile). No-op on machines without brew.
if [[ -x /opt/homebrew/bin/brew && ":$PATH:" != *":/opt/homebrew/bin:"* ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

typeset -U path
path=("$HOME/go/bin" "$HOME/.local/bin" $path)

# Rust toolchain installed via rustup (macOS); no-op elsewhere.
[[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"

# ---------------------------------------------------------------------------
# Environment
# ---------------------------------------------------------------------------
export EDITOR=nvim

# ---------------------------------------------------------------------------
# herdr: launch or attach the default session for interactive shells. Done
# before the heavier setup below so the outer shell hands off to herdr quickly;
# the shell inside each pane re-runs this file with $HERDR_ENV set and skips
# this block.
# ---------------------------------------------------------------------------
# Start the server if needed and create the 'default' workspace in ~ if missing.
# Never focuses it: the CLI's focus is global and would move every attached
# terminal. On a cold start it is the only workspace, so the first terminal
# lands there. Needs jq; skipped without it.
herdr_ensure_default() {
  local json id i
  command -v jq >/dev/null || return
  for i in {1..20}; do
    json=$(herdr workspace list 2>/dev/null) && break
    (( i == 1 )) && nohup herdr server >/dev/null 2>&1 &!
    sleep 0.25
  done
  [[ -n "$json" ]] || return
  id=$(jq -r 'first(.result.workspaces[] | select(.label == "default") | .workspace_id) // empty' <<<"$json")
  [[ -n "$id" ]] || herdr workspace create --cwd "$HOME" --label default --no-focus >/dev/null
}

# Require a terminal: Claude Desktop runs an interactive shell at login to read its
# environment, and a server started there has no session bus or keyring access.
if [[ -o interactive && -t 0 && -t 1 && -z "$HERDR_ENV" ]] && (( $+commands[herdr] )); then
  herdr_ensure_default
  herdr
fi

# Inside herdr: Claude Code does not recognize the terminal, so force the image
# thumbnails it shows by default in Ghostty.
if [[ -n "$HERDR_ENV" ]]; then
  export CLAUDE_CODE_FORCE_TERMINAL_IMAGES=1 CLAUDE_CODE_IMAGE_THUMBNAILS=1
fi

# Inside herdr: report the closest jj bookmark ancestor as the workspace's
# $jj_status token (shown in the spaces list; git HEAD is detached in colocated
# jj repos, so herdr's own branch row is empty). Only calls herdr on change.
if [[ -o interactive && -n "$HERDR_ENV" ]] && (( $+commands[jj] )); then
  herdr_report_jj() {
    local bm
    # jj errors outside a repo; that is expected and means "no status".
    bm=$(jj --ignore-working-copy log -r 'heads(::@ & bookmarks())' --no-graph -T 'bookmarks.join(" ")' 2>/dev/null)
    [[ "$bm" == "$_herdr_jj_last" ]] && return
    _herdr_jj_last=$bm
    if [[ -n "$bm" ]]; then
      herdr workspace report-metadata "$HERDR_WORKSPACE_ID" --source jj --token "jj_status=$bm" >/dev/null
    else
      herdr workspace report-metadata "$HERDR_WORKSPACE_ID" --source jj --clear-token jj_status >/dev/null
    fi
  }
  precmd_functions+=(herdr_report_jj)
fi

# ---------------------------------------------------------------------------
# Shell options
# ---------------------------------------------------------------------------
setopt AUTO_CD              # bare directory name (e.g. `..`) chdirs into it
setopt AUTO_PUSHD           # cd pushes the old directory onto the dir stack
setopt PUSHD_IGNORE_DUPS    # keep the dir stack free of duplicates
setopt INTERACTIVE_COMMENTS # allow # comments on the command line (safe pastes)
setopt COMPLETE_IN_WORD     # complete from the cursor, not just the word end
setopt ALWAYS_TO_END        # after completing, move the cursor to the word end
setopt EXTENDED_GLOB        # ^ ~ # glob operators and (#q...) qualifiers
setopt NO_BEEP              # stay quiet on completion/edit errors

# ---------------------------------------------------------------------------
# History
# ---------------------------------------------------------------------------
HISTFILE="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/history"
HISTSIZE=100000
SAVEHIST=100000
mkdir -p "${HISTFILE:h}"
setopt HIST_IGNORE_DUPS    # ignoreDups
setopt HIST_IGNORE_SPACE   # ignoreSpace
setopt SHARE_HISTORY       # share
setopt EXTENDED_HISTORY    # extended
setopt HIST_VERIFY         # show !-expansions in the buffer before running them
setopt HIST_REDUCE_BLANKS  # collapse redundant whitespace before saving

# ---------------------------------------------------------------------------
# Completion (skip if a parent already ran compinit, e.g. Home Manager)
# ---------------------------------------------------------------------------
if ! (( $+functions[compdef] )); then
  autoload -Uz compinit
  # A full compinit scan is slow: run it at most once a day, otherwise trust
  # the dump with -C. -i skips insecure (e.g. world-writable Homebrew) fpath
  # dirs instead of prompting. Delete the dump to refresh immediately.
  () {
    setopt local_options extended_glob
    local dump="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
    mkdir -p "${dump:h}"
    if [[ -n "$dump"(#qN.mh-24) ]]; then
      compinit -C -d "$dump"
    else
      compinit -i -d "$dump"
      # compinit won't bump an unchanged dump's mtime; touch it so the daily
      # -C window restarts.
      [[ -f "$dump" ]] && touch "$dump"
    fi
  }
fi

# Smart-case completion: exact match first, then case-insensitive fallback.
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}'

# Tool completions, loaded after compinit so compdef is available.
_zsh_comp_file="${${(%):-%x}:A:h}/completions.zsh"
[[ -r "$_zsh_comp_file" ]] && source "$_zsh_comp_file"
unset _zsh_comp_file

# ---------------------------------------------------------------------------
# Plugins: hand-rolled bootstrap. Clone on first run, then source.
# zsh-syntax-highlighting must be sourced last.
# ---------------------------------------------------------------------------
ZSH_PLUGIN_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins"

_zsh_load_plugin() {
  local name="$1" url="$2" file="$3"
  local dir="$ZSH_PLUGIN_DIR/$name"
  if [[ ! -e "$dir/$file" ]]; then
    (( $+commands[git] )) || { print -u2 "zsh: git missing, cannot install $name"; return 1; }
    print -P "%F{cyan}zsh: installing plugin $name%f"
    git clone --depth=1 "$url" "$dir" || return 1
  fi
  source "$dir/$file"
}

# fzf-tab renders zsh's Tab completion menu through fzf. Must be sourced after
# compinit (above) and before the plugins that wrap completion widgets
# (zsh-autosuggestions below, and zsh-syntax-highlighting at the end of the
# file); needs the fzf binary at runtime, so guard on it.
(( $+commands[fzf] )) && _zsh_load_plugin fzf-tab \
  https://github.com/Aloxaf/fzf-tab fzf-tab.plugin.zsh
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
# Skip rebinding the autosuggest widgets on every precmd (faster), and compute
# suggestions asynchronously. Both must be set before the plugin is sourced.
ZSH_AUTOSUGGEST_MANUAL_REBIND=1
ZSH_AUTOSUGGEST_USE_ASYNC=1
_zsh_load_plugin zsh-autosuggestions \
  https://github.com/zsh-users/zsh-autosuggestions zsh-autosuggestions.zsh

# zsh-syntax-highlighting is loaded at the very end of this file: it wraps every
# existing ZLE widget at source time, so it must come after all custom widgets
# (the Ctrl-R/Ctrl-E widgets below) have been defined. _zsh_load_plugin is kept
# around until then.

# ---------------------------------------------------------------------------
# fzf-tab styling (only meaningful when the plugin loaded above)
# ---------------------------------------------------------------------------
if (( $+commands[fzf] )); then
  # Let fzf-tab own the menu: stop the completion system drawing its own.
  zstyle ':completion:*' menu no
  # Group candidates under a header so fzf-tab can show/switch groups.
  zstyle ':completion:*:descriptions' format '[%d]'
  # Colourise file/dir candidates from LS_COLORS when it's set.
  zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
  # Move between completion groups with < and >.
  zstyle ':fzf-tab:*' switch-group '<' '>'
  # Preview directory contents when completing cd. Guard eza as the file does
  # for its other optional tools.
  (( $+commands[eza] )) && \
    zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
  # Preview file/dir arguments for these commands. Scoped per command: a
  # catch-all would draw an empty pane for non-path candidates.
  (( $+commands[eza] && $+commands[bat] )) && () {
    local preview='if [[ -d $realpath ]]; then eza -1 --color=always $realpath
      elif [[ -f $realpath ]]; then bat --color=always --style=plain $realpath
      fi'
    local cmd
    for cmd in nvim bat cp mv rm ln source jq open; do
      zstyle ":fzf-tab:complete:$cmd:*" fzf-preview $preview
    done
  }
fi

# ---------------------------------------------------------------------------
# Tool integrations (each guarded so missing binaries are harmless)
# ---------------------------------------------------------------------------
# Keep Claude Code's worktrees out of zoxide, so `cd <project>` never lands in
# one (`jw` reaches them). Setting this replaces the default, $HOME, so repeat it.
export _ZO_EXCLUDE_DIRS="$HOME:$HOME/.claude/worktrees/*"
# zoxide owns cd (--cmd cd) and registers its own completion; `cdi` and
# `cd <space><tab>` open the interactive picker.
(( $+commands[zoxide] ))   && eval "$(zoxide init zsh --cmd cd)"
(( $+commands[starship] )) && eval "$(starship init zsh)"
(( $+commands[fzf] ))      && source <(fzf --zsh)
# atuin: record history (sync after `atuin login`). Keybindings disabled so the
# fzf widget below owns Ctrl-R and Up keeps zsh's default.
(( $+commands[atuin] ))    && eval "$(atuin init zsh --disable-up-arrow --disable-ctrl-r)"
# direnv: guard against a double hook if a parent already installed it (e.g.
# Home Manager's zsh integration on nixos), so this stays a no-op there.
(( $+commands[direnv] && ! $+functions[_direnv_hook] )) && eval "$(direnv hook zsh)"

# ---------------------------------------------------------------------------
# Keybindings
# ---------------------------------------------------------------------------
# Explicit vi mode; must precede the bindkey calls below.
bindkey -v
# Esc disambiguation delay, 10ms units (default 40 feels sluggish).
KEYTIMEOUT=1

bindkey '^F' fzf-cd-widget

# Ctrl-R: fzf over atuin's history, overriding fzf's own $HISTFILE binding.
# Newest-first, deduped to the most recent; newline-delimited for awk portability.
if (( $+commands[atuin] && $+commands[fzf] )); then
  _atuin_fzf_history() {
    local selected
    selected=$(
      atuin history list --cmd-only --reverse false \
        | awk '!seen[$0]++' \
        | fzf --scheme=history --height 40% --reverse \
              --prompt 'history> ' --query "$LBUFFER"
    ) || return
    BUFFER="$selected"
    CURSOR=$#BUFFER
  }
  zle -N _atuin_fzf_history
  bindkey '^R' _atuin_fzf_history
fi

# Ctrl-E: fzf over env vars, inserting $NAME at the cursor (shadows end-of-line).
if (( $+commands[fzf] )); then
  _fzf_env_widget() {
    local selected
    selected=$(printenv | sort | fzf --height 40% --reverse --prompt 'env> ') || return
    LBUFFER+="\$${selected%%=*}"
    zle redisplay
  }
  zle -N _fzf_env_widget
  bindkey '^E' _fzf_env_widget
fi

# ---------------------------------------------------------------------------
# Aliases
# ---------------------------------------------------------------------------
# Repo lives at ~/nixos-config on nixos and ~/.config/nixos-config on macOS.
for _nixconfig in "$HOME/.config/nixos-config" "$HOME/nixos-config"; do
  [[ -d "$_nixconfig" ]] && break
done

# Named directories: ~dev and ~nix.
[[ -d "$HOME/Developer" ]] && hash -d dev="$HOME/Developer"
[[ -d "$_nixconfig" ]] && hash -d nix="$_nixconfig"

alias nixconfig="nvim $_nixconfig"
alias vimconfig="nvim $_nixconfig/dotfiles/nvim"
alias dt="ssh jesal@deepthought"
# Require a terminal, so that coding agents get the real commands. Without one, eza
# reads file names from stdin when given no path: it hangs or lists nothing.
if [[ -t 0 ]]; then
  alias ls="eza"
  alias l="eza -al"
  alias ll="eza -al"
  alias cat="bat --paging=never"
fi
alias gg="jj"
alias g="jj"
alias j="jj"
alias oc="opencode"
alias c="claude"
alias ca="claude agents"
# Layered over agy's own settings.json, where it saves machine-local state such
# as trustedWorkspaces.
alias agy="agy --settings $_nixconfig/dotfiles/generated/antigravity/settings.json"
# Layered over ~/.codex/config.toml, where Codex saves machine-local state. These
# subcommands reject --profile.
codex() {
  case ${1-} in
    app|app-server|completion|debug|doctor|exec-server|features|help|login|logout|migrate-rollouts|plugin|remote-control|update|--version|-V|--help|-h)
      command codex "$@" ;;
    *) command codex --profile shared "$@" ;;
  esac
}
# noglob lets questions contain ? and * unquoted; quote other shell characters,
# with single quotes for $ and backticks.
alias ask="noglob $_nixconfig/dotfiles/claude/ask.sh"
alias v="nvim"
alias vi="nvim"
alias vim="nvim"

# kubernetes
alias k="kubectl"
# kube.fzf — interactive kubectl/context/namespace picker via fzf. Lives next to
# this file, resolved via a path relative to it (:A resolves symlinks) so it works
# whether ~/.zshrc is symlinked on non-nix machines or sourced by Home Manager.
# `kube` opens the menu (or takes a subcommand: p d j cj sc sn). It reimplements
# kubectx/kubens via plain kubectl, so kc/kn and the full kubectx/kubens names
# all route through it; pass a name (e.g. `kubens prod`) to switch directly, or
# omit it for the fzf picker. Falls back to the standalone tools only when fzf or
# the script isn't available.
_kube_fzf="${${(%):-%x}:A:h}/kube.fzf"
if [[ -x "$_kube_fzf" ]] && (( $+commands[fzf] )); then
  alias kube="'$_kube_fzf'"
  alias kc="'$_kube_fzf' sc"
  alias kn="'$_kube_fzf' sn"
  alias kubectx="'$_kube_fzf' sc"
  alias kubens="'$_kube_fzf' sn"
else
  (( $+commands[kubectx] )) && alias kc="kubectx"
  (( $+commands[kubens] ))  && alias kn="kubens"
fi
unset _kube_fzf
# colourised kubectl, only when kubecolor is installed (else kubectl would break)
(( $+commands[kubecolor] )) && alias kubectl="kubecolor"

# pr.fzf — interactive GitHub PR picker
_pr_fzf="${${(%):-%x}:A:h}/pr.fzf"
if [[ -x "$_pr_fzf" ]] && (( $+commands[fzf] && $+commands[gh] )); then
  alias pr="'$_pr_fzf'"
fi
unset _pr_fzf

# review.fzf — GitHub PRs awaiting your review (cross-repo)
_review_fzf="${${(%):-%x}:A:h}/review.fzf"
if [[ -x "$_review_fzf" ]] && (( $+commands[fzf] && $+commands[gh] )); then
  alias review="'$_review_fzf'"
fi
unset _review_fzf

# jj.fzf — interactive Jujutsu change/bookmark picker via fzf. Resolved the same
# way as kube.fzf above. `jf` opens the menu; `jjl`/`jjb` jump
# straight to the log/bookmark subcommands. The jj binary keeps its own aliases
# (j/jj/gg/g).
_jj_fzf="${${(%):-%x}:A:h}/jj.fzf"
if [[ -x "$_jj_fzf" ]] && (( $+commands[fzf] && $+commands[jj] )); then
  alias jf="'$_jj_fzf'"
  alias jjl="'$_jj_fzf' l"
  alias jjb="'$_jj_fzf' b"
fi
unset _jj_fzf

# jw [query] — cd into one of this repo's jj workspaces, including Claude Code's
# worktrees (dotfiles/claude/hooks/worktree-create.sh); `jw default` returns to
# the main checkout. The preview is as of each workspace's last snapshot.
if (( $+commands[fzf] && $+commands[jj] )); then
  jw() {
    local dir
    # root is last so a tab in a path cannot shift the other columns; {2} sits
    # outside the double quotes, where fzf's quoting of it holds.
    dir=$(jj workspace list --ignore-working-copy \
        -T 'join("\t", name, target.commit_id(), target.description().first_line(), root) ++ "\n"' |
      fzf --delimiter '\t' --with-nth 1,3 --nth 1 --accept-nth -1 --select-1 --exit-0 --query "${1-}" \
        --reverse --prompt 'workspace> ' --preview-window 'up:border-down' \
        --preview 'COLUMNS=$FZF_PREVIEW_COLUMNS jj log --ignore-working-copy --color=always --stat -r "trunk().."{2}') || return
    # jj renders the root of a workspace whose directory is gone as <Error: ...>.
    [[ -d $dir ]] || { print -ru2 -- "jw: $dir"; return 1 }
    cd "$dir"
  }
fi

alias tf="terraform"
alias dev="cd ~/Developer"
# open the current directory in the OS file manager (macOS `open`, else xdg-open)
if (( $+commands[open] )); then
  alias ofd="open ."
elif (( $+commands[xdg-open] )); then
  alias ofd="xdg-open ."
fi
unset _nixconfig

# ---------------------------------------------------------------------------
# Syntax highlighting: must be sourced last. It wraps every ZLE widget that
# exists at source time, so it has to come after all custom widgets defined
# above (the Ctrl-R/Ctrl-E pickers) to highlight and coexist with them.
# ---------------------------------------------------------------------------
_zsh_load_plugin zsh-syntax-highlighting \
  https://github.com/zsh-users/zsh-syntax-highlighting zsh-syntax-highlighting.zsh
unfunction _zsh_load_plugin

# ---------------------------------------------------------------------------
# Machine-specific overrides (not tracked in the repo)
# ---------------------------------------------------------------------------
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
