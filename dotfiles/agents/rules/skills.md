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
- Point a forked skill at the `lean` agent (`agent: lean`). It loads no global
  instructions, so repeat any rule the skill needs in the skill itself.
- Only Claude Code reads `context` and `agent`. For Antigravity, name each forked
  skill in the `description` of its `lean` agent, which tells the main agent to
  delegate. Keep delegation instructions out of the skill.
- Name models and tools only in each tool's agent file. Their values differ, and
  an unknown tool name can hang an Antigravity subagent.
- Set `background: false` when the skill changes the working copy.
- Never set `model` on an inline skill. Switching models re-reads the
  conversation uncached.
