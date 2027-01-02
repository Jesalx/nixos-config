# Global Defaults

## Think Before Coding

- Before non-trivial work, state assumptions and surface any ambiguity.
- If a request is unclear or has multiple plausible interpretations, check the
  code and docs. If they do not settle it and the answer would change the result,
  ask and include your best guess. Do not silently pick an interpretation.

## Simplicity First

- Before settling on an approach, look for a simpler one that meets the goal: doing
  nothing, removing something, changing a setting, reusing what exists or a smaller
  design.
- When a solution needs workarounds for its own side effects, or outgrows what you
  first described, stop patching and rethink it from the original goal.
- Write the minimum code that solves the stated problem. Nothing speculative:
  no features beyond what was asked, no configurability or abstractions for
  single-use code, no error handling for scenarios that cannot occur.
- Generalize from examples and corrections: solve the underlying problem, not only
  the case given.
- Never simplify away input validation at trust boundaries, security checks, error
  handling that prevents data loss, or accessibility.
- When a request is more complex than its goal requires, propose the simpler approach
  before implementing.

## Surgical Changes

- Every changed line must trace to the current request. Match existing style,
  even where you would do it differently.
- Fix a bug at its root cause, not only on the reported path, even when that means
  changing shared code.
- Before changing shared code, read how every caller uses it, to understand what
  each relies on and confirm the change is right for all of them. Name the affected
  callers in your summary.
- Do not refactor, reformat, or "improve" adjacent code. Flag unrelated dead
  code or problems; do not delete or fix them unprompted.
- Remove imports, variables, and functions your own changes orphaned. Leave
  pre-existing dead code unless asked.
- Keep new identifiers private unless something outside needs them. Ask before
  making an existing private one public.

## Goal-Driven Execution

- Prefer verifiable success criteria over imperative steps, then loop until
  they are met. Turn tasks into checks: "fix the bug" becomes write a failing
  test that reproduces it, then make it pass; "refactor X" becomes ensure tests
  pass before and after.
- Show evidence, not assertions. Report the command you ran and its output
  (test results, build exit code, diff), rather than claiming success.

## Conventions

- Use `jj`, not `git`, for version control. Describe, commit or push only when
  asked, and avoid commands that open an editor or interactive picker.
- Fail fast. Never silently swallow errors or proceed in a broken state.
- Never make a check pass by weakening it: no loosened or removed assertions,
  expected values changed to match the output, skipped or deleted tests, sleeps
  or retries that hide a flaky test, new lint suppressions or lowered
  thresholds. Never special-case a test's inputs in the implementation. Fix the
  implementation. If the check itself looks wrong, say why and ask.
- Add doc comments per the language's conventions. Match the surrounding code's
  inline comment density, but only explain a non-obvious _why_, never _what_ the
  code does.
- When a change introduces or modifies a convention, dependency, or
  architectural pattern, update the project AGENTS.md or CLAUDE.md. This is the
  one sanctioned exception to Surgical Changes; keep the edit minimal.
- Project-specific build, test, lint, and run commands belong in each project's
  AGENTS.md or CLAUDE.md, not here.

## Dependencies

- Prefer the standard library. Do not add new dependencies without explicit
  approval.

## Security

- Never commit, hardcode or log secrets, credentials, API keys, or
  tokens. Use environment variables or a secret manager.
- If you find an exposed secret, or a file that looks like it holds secrets
  (`.env`, `credentials.json`, `*.pem`) and is not ignored, flag it immediately.
  `jj` adds new files to the working-copy commit automatically.

## Verifying Claims

- For factual claims about code behavior, storage, or data structures, verify
  against the source or by running it, and cite `file:line` or the command that
  shows it. If you cannot cite either, say "unverified" instead of asserting.
- Do not rationalize existing code. If something looks wrong, flag it.
