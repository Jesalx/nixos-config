---
name: pr
description: Push the committed jj changes to a new branch and open a GitHub pull request. Only invoke when the user explicitly asks to open a pull request.
disable-model-invocation: true
argument-hint: "[draft, or context for the description]"
allowed-tools: Bash(jj git fetch *), Bash(jj git remote list *), Bash(jj st *), Bash(jj log *), Bash(jj diff *), Bash(jj git push --named *), Bash(gh repo view *), Bash(gh pr create *)
---

Open one pull request with every commit in `trunk()..@-`. Use `jj`, never `git`. Do
not ask for confirmation.

1. Run `jj git fetch`, then `jj st`. If the working copy has changes, stop and ask
   the user to commit them first.
2. Read the commits with `jj log -r 'trunk()..@-'` and the whole change with
   `jj diff --git -r 'trunk()..@-'`. Stop if:
   - there are no commits
   - the diff contains a secret, credential or key. Report the file and line without
     repeating the secret
   - a commit before `@-` has a bookmark other than the default branch, since it may
     belong to another pull request
3. Get the `origin` URL from `jj git remote list`, then run
   `gh repo view <url> --json nameWithOwner,visibility,defaultBranchRef,pullRequestTemplates`.
   A `jj` workspace has no `.git`, so `gh` cannot find the repo or branch by itself.
4. Write the title and description as described below.
5. Push with `jj git push --named '<branch>=@-'`. If `@-` already has a
   bookmark other than the default branch, use that as the branch and push it with
   `jj git push -b <branch>`. Never push the default branch.
6. Create the pull request. Add `--draft` only if the user asked for a draft:
   `gh pr create -R <nameWithOwner> --base <default branch> --head <branch> --title '<title>' --body-file - <<'EOF'
<description>
EOF`
7. Reply with the pull request's URL, title and description.

If a push or `gh` command fails, report the error and stop.

## Branch

`<type>/<short-slug>`, with the title's type and two to four words in kebab case, such
as `feat/pr-skill`.

## Title

- Use Conventional Commits: `type(scope): summary`, in lowercase and the imperative
  mood, with no period and at most 72 characters. The scope is optional
- For a single commit, reuse its first line
- For several, name what they achieve together instead of listing them

## Description

Fill in the repo's own template from `pullRequestTemplates`. If it has several, pick
the one that fits the change. If it has none, use
`~/.agents/skills/pr/template.md`.

- Keep the template's headings and order, and replace its comments with content. In
  our template, drop a section that has nothing to say, except Testing
- Take the reason for the change from the conversation, the commits or the user's
  arguments. If none of them gives it, ask before pushing. Do not guess
- List only checks that ran in this conversation or that the user reported. If there
  were none, say that the change was not tested
- Tick a checklist item only if it is true
- Write for a reviewer who has not seen the conversation, and do not mention it. Leave
  out private details, such as internal hostnames, when the repo is public
- Keep it as short as the change allows. A small fix needs a sentence per section
- Do not wrap lines, because GitHub renders each line break
