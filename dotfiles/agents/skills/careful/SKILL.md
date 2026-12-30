---
name: careful
description: Block destructive shell commands for the rest of the session.
disable-model-invocation: true
hooks:
  PreToolUse:
    - matcher: "Bash|Monitor"
      hooks:
        - type: command
          command: "bash ~/.agents/skills/careful/check.sh"
          # Without this, a missing, broken or timed-out script lets the command run.
          onFailure: block
---

For the rest of this session, do not run:

- a recursive `rm`, or `find` with `-delete` or `-rm`
- `DROP TABLE`, `DROP DATABASE` or `DROP SCHEMA`
- a force-push, or any `jj` push, which can force-push without a flag
- `git push` with `--delete`, `-d` or `:<branch>`, which delete a remote branch
- `kubectl delete`

Do not get the same effect another way. Show the user the command and let them run it.

A hook enforces this, but not inside subagents. Repeat these rules in the prompt of
any subagent that can run commands.
