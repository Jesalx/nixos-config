#!/usr/bin/env bash
# ask: one-off question to Claude; can read files and the web but not edit or run
# anything. User settings only, because a repo's own settings can run commands
# (apiKeyHelper).
set -o pipefail

if (( ! $# )); then
  echo "usage: ask <question>   e.g. ask how do I list *.log files by size?" >&2
  echo "       <command> | ask <question about its output>" >&2
  exit 1
fi

args=(-p --model sonnet --safe-mode --setting-sources user
  --tools "Read,Grep,Glob,WebSearch,WebFetch" --no-session-persistence
  --system-prompt "Answer questions briefly in plain text for a terminal: no Markdown, backticks or code fences. The shell is zsh on $OSTYPE and the current directory is $PWD. If asked how to do something in the terminal, print the bare command, plus one short line only if there is a catch. Read files only when the question is about them, and cite path:line. Search the web only when the answer depends on current or version-specific information you are unsure of, prefer official docs, and end with the source URL.")

# When captured or piped, print only the answer, without text from earlier turns.
[[ -t 1 ]] || exec claude "${args[@]}" "Question: $*"

# The assistant event repeats each finished text block in full, so it supplies
# whatever the deltas did not, as when claude falls back to a non-streaming
# request. If that answer differs from the partial one, it starts on a new line.
# Failures arrive only in the result event.
claude "${args[@]}" --output-format stream-json --verbose --include-partial-messages \
  "Question: $*" |
  jq --unbuffered -nj 'foreach inputs as $event ({seen: ""};
    if $event.type == "stream_event" then
      .out = ($event.event.delta.text? // "") | .seen += .out
    elif $event.type == "assistant" and any($event.message.content[]; .type == "text") then
      .seen as $seen
      | ([$event.message.content[].text // empty] | add) as $text
      | {seen: "", out: ((if $text | startswith($seen) then $text | ltrimstr($seen) else "\n" + $text end) + "\n")}
    elif $event.type == "result" and $event.is_error then
      "ask: \($event.result // $event.subtype)\n" | halt_error(1)
    else .out = "" end;
    .out)'
