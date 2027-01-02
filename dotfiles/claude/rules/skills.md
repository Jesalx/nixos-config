---
paths:
  - "**/skills/**/SKILL.md"
  - "**/agents/**/*.md"
---

# Skills and Agents

- Write skills so that any agent can run them. Point to bundled files through
  `~/.claude/skills/`, which the generator rewrites for other tools, and to shared
  rules through `~/.agents/rules/`. Omit `$ARGUMENTS`: only Claude Code expands it,
  and it appends the arguments when the placeholder is missing.
- Keep a skill's `description` out of sessions that do not need it. The body loads
  only on use, but the description of every skill the model can invoke loads each
  session. Pick the first that fits:
  - Only run on request: set `disable-model-invocation: true`.
  - Specific to one repo: put it in that repo's `.claude/skills/` (Claude
    Code) or `.agents/skills/` (Antigravity).
  - Tied to file types: list globs in `paths:`. Claude Code then hides the skill,
    including `/name`, until it reads a matching file. Antigravity ignores it.
  - Otherwise, keep the description to what the skill does and when to use it.
- Make the `description` of a skill the model can invoke slightly pushy, because
  agents tend to underuse skills. Name the situations that should trigger it,
  including ones where the user does not name the topic or where the task looks
  easy enough to do without the skill.
- State in the `description` when a skill must only run on request. Other agents
  may ignore `disable-model-invocation`.
- Give a skill one job, and make it do that job well.
- Cut any line that would not change what the agent does.
- Do not repeat what the global instructions already say, unless the skill runs
  without them.
- In a skill meant to work anywhere, leave out steps and tools that only suit some
  environments.
- Write user agents in Claude Code's format, in `~/.claude/agents/`. After changing
  an agent or a skill, run `task agents:generate` in the dotfiles repo to update the
  other tools.
- Fork a skill (`context: fork`) when its task needs only its instructions and
  the files it reads. Keep it inline when it needs the conversation, or when it
  mostly runs in short sessions.
- Point a forked skill at the `lean` agent (`agent: lean`). It loads no global
  instructions, so repeat any rule the skill needs in the skill itself. Give the skill
  its own agent only if it needs a stronger model or the project's instructions.
- Only Claude Code reads `context` and `agent`. For other tools, the generator names
  each forked skill in the `description` of its agent, which tells the main agent to
  delegate. Keep delegation instructions out of the skill.
- Name a research agent `<area>-researcher`. The `research` skill finds agents by
  that suffix and picks one by `description`.
- Name models and tools only in an agent's frontmatter, which the generator
  translates. Their values differ between tools.
- Set `background: false` when the skill changes the working copy, or when another skill
  needs its result before going on.
- Never set `model` on an inline skill. Switching models re-reads the
  conversation uncached.
