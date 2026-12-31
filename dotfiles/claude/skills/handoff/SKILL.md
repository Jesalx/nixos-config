---
name: handoff
description: Write a summary of this conversation that a fresh session or another agent can continue from. Only invoke when the user explicitly runs /handoff.
disable-model-invocation: true
argument-hint: "[what the next session will do]"
---

Write a handoff document for an agent that has not seen this conversation. If the user
said what the next session is for, keep only what serves it.

Save it as a Markdown file in the session's scratchpad or temporary directory, not in
the project. Include:

- **Goal:** what the user wants, and how to tell when it is done
- **State:** what is finished, what is in progress, and what is uncommitted. Say which
  checks ran and their results
- **Decisions:** what the user chose or turned down, with the reason if they gave one
- **Findings:** facts that took work to learn, and approaches that failed
- **Next:** the next step, then open questions and anything waiting on the user

Rules:

- Start with the date, the time and the project's absolute path. Tell the reader to
  check the current state before acting, because it may have changed since.
- Link to files, commits, issues and docs by path, ID or URL instead of repeating them.
  Copy in anything the next session needs that exists only in this conversation.
- Quote the user's instructions and limits where the exact words matter.
- Keep it as short as the work allows, and leave out sections with nothing to say.

Reply with the file's full path and a one-line prompt that starts the next session from
it. Mention that a reboot can clear a temporary directory.
