---
paths:
  - "**/skills/**/SKILL.md"
  - "**/agents/**/*.md"
---

# Skills and Agents

- Fork a skill (`context: fork`) when its task needs only its instructions and
  the files it reads. Keep it inline when it needs the conversation, or when it
  mostly runs in short sessions.
- Point a forked skill at a lean agent (`agent: <name>`): the fewest `tools`,
  `omitClaudeMd: true`, and any rule it still needs repeated in the agent body.
- Set `background: false` when the skill changes the working copy.
- Never set `model` on an inline skill. Switching models re-reads the
  conversation uncached.
