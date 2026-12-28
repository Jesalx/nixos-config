---
name: careful
description: Block destructive shell commands for the rest of the session.
disable-model-invocation: true
hooks:
  PreToolUse:
    - matcher: "Bash|Monitor"
      hooks:
        - type: command
          # Only exit code 2 denies, so a missing or broken script must not fall through.
          command: "bash ~/.agents/skills/careful/check.sh || exit 2"
---

For the rest of this session, do not run:

- a recursive `rm`
- `DROP TABLE`, `DROP DATABASE` or `DROP SCHEMA`
- a force-push, or any `jj` push, which can force-push without a flag
- `kubectl delete`

Do not get the same effect another way. Show the user the command and let them run it.

A hook enforces this, but not inside subagents. Repeat these rules in the prompt of
any subagent that can run commands.
