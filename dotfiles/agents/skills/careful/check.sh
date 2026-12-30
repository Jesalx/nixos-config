#!/usr/bin/env bash
# PreToolUse hook for the careful skill: denies destructive Bash commands.
# It matches the command's text, so it stops accidents, not deliberate evasion.
set -euo pipefail

command=$(jq -er .tool_input.command)
# grep matches one line at a time, so join continued lines first.
command=${command//$'\\\n'/ }

start='(^|[^[:alnum:]_.-])'
args='[[:space:]]([^;|&]*[[:space:]])?'

deny() {
  if grep -qiE -- "$start$2" <<<"$command"; then
    echo "Blocked by /careful: $1. Do not work around this; ask the user to run it." >&2
    exit 2
  fi
}

deny "recursive rm" "rm$args-(-|[a-z]*)r"
# Claude Code's shell runs find as bfs, where -rm is another name for -delete.
deny "find -delete" "find$args-(delete|rm)([^[:alnum:]_-]|$)"
deny "SQL DROP" "drop[[:space:]]+(table|database|schema)"
deny "git force-push" "git${args}push$args(--force|-[a-z]*f|[+])"
deny "remote branch deletion" "git${args}push$args(--delete|-[a-z]*d|:)"
# The short names are the aliases from .zshrc, which Claude Code's shell also loads.
# Excluding quotes keeps a commit message that mentions a push from matching.
deny "jj push, which can force-push" "(jj|j|gg?)[[:space:]]([^;|&\"']*[[:space:]])?push([^[:alnum:]_-]|$)"
deny "kubectl delete" "(kubectl|kubecolor|k)${args}delete([[:space:]]|$)"
