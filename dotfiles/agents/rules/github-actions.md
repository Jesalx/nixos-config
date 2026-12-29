---
paths: "**/.github/workflows/**"
trigger: glob
globs: "**/.github/workflows/**"
---

# GitHub Actions

## Workflow structure

- Include `workflow_dispatch` in every workflow except reusable ones, so it can be
  triggered manually
- Use `paths` filters on push/pull_request triggers to avoid unnecessary runs, and
  include the workflow file itself. Do not filter a workflow whose checks are
  required to merge: a skipped workflow leaves them pending and blocks the merge
- Prefer parallel independent jobs (format, lint, test) over a single sequential job
- Name workflows and jobs in lowercase for consistency (e.g., `name: neovim`,
  `name: format`)

## Performance

- Cache language-specific dependencies (module caches, build caches, package
  manager caches) to avoid redundant downloads and rebuilds

## Security

- Prefer `${{ github.token }}` where its permissions suffice. Otherwise prefer a
  GitHub App token over a personal access token
- Prefer first-party (`actions/*`) and verified-creator actions over community
  actions to reduce supply chain risk
- Use `pull_request`, not `pull_request_target`, for PR-triggered workflows. If one
  needs `pull_request_target`, never check out or run the pull request's code in it

## Testing and validation

- After editing a workflow, validate with `actionlint` if available
- When adding a new tool or linter, add both a CI job and local tooling so
  developers can run the same checks locally

## Style

- Scope `env:` to the narrowest level needed. Prefer step-level over job-level
  over workflow-level to avoid unintended variable leakage between steps/jobs
