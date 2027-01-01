---
name: pr
description: Push the committed jj changes to a new branch and open a GitHub pull request. Only invoke when the user explicitly asks to open a pull request.
disable-model-invocation: true
argument-hint: "[draft, or context for the description]"
allowed-tools: Bash(jj git fetch *), Bash(jj git remote list *), Bash(jj st *), Bash(jj log *), Bash(jj diff *), Bash(set -o pipefail), Bash(betterleaks stdin *), Bash(jj git push --named *), Bash(gh repo view *), Bash(gh pr create *)
---

Open one pull request with every commit in `trunk()..@-`. Do not ask for
confirmation.

1. Run `jj git fetch`, then `jj st`. If the working copy has changes, stop and ask
   the user to commit them first.
2. Read the commits with `jj log -r 'trunk()..@-'` and the whole change with
   `jj diff --git --from 'fork_point(trunk() | @-)' --to @-`. Stop if there are no
   commits.
3. Scan each commit, since a secret removed by a later one is still pushed:
   `set -o pipefail; jj log -p --git --no-graph -r 'trunk()..@-' | betterleaks stdin --git-diff --redact --no-banner`.
   Stop if it exits non-zero, or if your review finds a secret, credential or key.
   Report the file and line without repeating the secret.
4. Get the `origin` URL from `jj git remote list`, then run
   `gh repo view <url> --json nameWithOwner,defaultBranchRef,pullRequestTemplates`.
   Always pass `gh` the repo and branch: `jj` keeps Git's HEAD detached, and a
   workspace that is not colocated has no `.git`.
5. Write the title and description as described below.
6. Push to a new branch with `jj git push --named '<branch>=@-'`.
7. Create the pull request. Add `--draft` only if the user asked for a draft:
   `gh pr create -R <nameWithOwner> --base <default branch> --head <branch> --title '<title>' --body-file - <<'EOF'
<description>
EOF`
8. Reply with the pull request's URL.

## Branch

`<type>/<short-slug>`, with the title's type and two to four words in kebab case, such
as `feat/pr-skill`.

## Title

- Use Conventional Commits: `type(scope): summary`, in lowercase and the imperative
  mood, with no period and at most 72 characters. The scope is optional
- For a single commit, reuse its first line
- For several, name what they achieve together instead of listing them

## Description

Fill in the repo's own template from `pullRequestTemplates`. If it has none, use
`~/.claude/skills/pr/template.md`. Keep the headings and replace the comments with
content.

- Take the reason for the change from the conversation, the commits or the user's
  arguments. If none of them gives it, ask before pushing. Do not guess
- List only checks that ran in this conversation or that the user reported. If there
  were none, say that the change was not tested
- Write for a reviewer who has not seen the conversation, and do not mention it
- Leave out secrets and private details, such as internal hostnames
- Keep it as short as the change allows. A small fix needs a sentence per section
- Do not wrap lines, because GitHub renders each line break
