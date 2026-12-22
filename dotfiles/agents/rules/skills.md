---
paths:
  - "**/skills/**/SKILL.md"
  - "**/agents/**/*.md"
trigger: glob
globs: "**/skills/**/SKILL.md, **/agents/**/*.md"
---

# Skills and Agents

- Write skills so that any agent can run them. Point to bundled files through
  `~/.agents/skills/` and shared rules through `~/.agents/rules/`. Omit
  `$ARGUMENTS`: only Claude Code expands it, and it appends the arguments when
  the placeholder is missing.
- State in the `description` when a skill must only run on request. Other agents
  may ignore `disable-model-invocation`.
- Fork a skill (`context: fork`) when its task needs only its instructions and
  the files it reads. Keep it inline when it needs the conversation, or when it
  mostly runs in short sessions.
- Point a forked skill at a lean agent (`agent: <name>`): the fewest `tools`,
  `omitClaudeMd: true`, and any rule it still needs repeated in the agent body.
- Set `background: false` when the skill changes the working copy.
- Never set `model` on an inline skill. Switching models re-reads the
  conversation uncached.
