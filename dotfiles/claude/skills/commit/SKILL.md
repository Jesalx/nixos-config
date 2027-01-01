---
name: commit
description: Commit the current jj changes with conventional commit messages, splitting unrelated changes into separate commits. Only invoke when the user explicitly asks to commit.
context: fork
agent: lean
background: false
disable-model-invocation: true
argument-hint: "[why, or other instructions]"
allowed-tools: Bash(jj diff *), Bash(set -o pipefail), Bash(betterleaks stdin *), Bash(jj split *), Bash(bash ~/.claude/skills/commit/split-patch.sh *), Bash(jj desc *), Bash(jj new *), Bash(jj log *)
---

Commit the current changes with conventional commit messages, one commit per
unrelated change. Use `jj`, never `git`.

Steps:

1. Run `jj diff --git` to review all current changes before committing any of them
2. Scan them with
   `set -o pipefail; jj diff --git | betterleaks stdin --git-diff --redact --no-banner`.
   If it exits non-zero, or your review finds a secret, credential or key, stop.
   Make no commits at all, not even for unrelated files: do not run `jj split`,
   `jj desc` or `jj new`. Report the file and line without repeating the secret
3. Group the changes by purpose, following the splitting rules below. Do not ask
   for confirmation
4. Commit every group except the last, leaving the rest in the working copy:
   - Whole files: `jj split -m '<message>' <paths>`, with paths relative to the
     current directory
   - Part of a file: pass a patch with only this group's changes, copied from the
     `jj diff --git` output and including any whole files in the group:
     `bash ~/.claude/skills/commit/split-patch.sh '<message>' <<'EOF'
<patch>
EOF`
5. Describe the last (or only) group by running: `jj desc --stdin <<'EOF'
<message>
EOF`
6. Run `jj new` to start a new change
7. If you split, run `jj log --stat -r '<first change id>::@-'` and check that each
   commit holds the intended changes

Splitting:

- Split only changes that serve different purposes and could be reverted
  independently. Keep a change with its tests, docs, config and call sites
- When unsure whether changes are related, keep them together
- Order the commits so that each one works without the later ones
- In a patch, leave out another group's change by dropping its `+` lines and
  turning its `-` lines into context. Line counts in `@@` headers may be wrong
- If a patch does not apply, nothing is committed. Fix it and retry once, then
  commit the file whole with the group it mostly belongs to and say so
- Never use `jj split` without paths or with `-i`, since both open an editor
- Do not split if the user asked for a single commit

Format:

```
<type>(<optional scope>): <short summary>

- <detail>
- <detail>
```

Rules:

- Write plain, precise prose: name what changed, with no filler, no inflated
  words and no em dashes
- First line must follow Conventional Commits: type(scope): summary
  - Types: feat, fix, refactor, chore, docs, test, perf, ci, build, style
  - Scope is optional but use it when the change is clearly scoped to a module/package
  - Summary is lowercase, imperative mood, no period, max 72 chars
- When one commit spans multiple concerns (they are related, or the user asked for a single commit):
  - Find the unifying intent or theme — what is this changeset _for_? Use that as the summary
  - If no single theme exists, use the highest-impact or primary change as the summary; secondary changes go in bullets
  - If changes span multiple types, pick the dominant type (e.g. a new feature with accompanying tests is still `feat`, not `test`)
  - If changes span multiple scopes, either use the parent scope or omit the scope entirely
  - Never list changes in the summary line (e.g. avoid "add x, fix y, update z")
- Bullet points are optional — only include them if they add meaningful detail not already clear from the first line
- Bullet points should cover _what specifically_ changed, not restate the summary
- Do not speculate about reasons or motivations for changes — only include _why_ if the user provided that context. Stick to what is observable in the diff
- There must be a blank line between the summary and the bullet points
- Do not include the ``` fences in the applied message
- Never `cd` — run all `jj` commands from the current working directory. `jj` works from any subdirectory within a repo, so changing directories is unnecessary and unwanted

Report:

List each commit in order: its change id, then its final message in a code block.
End there, with no other sections, unless one of these applies:

- The user asked for more than a commit, such as a push: say in a sentence how it went
- Something stopped you, or you did something differently from these steps: say what
  and why
