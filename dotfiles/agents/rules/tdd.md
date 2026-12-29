---
paths:
  - "**/*.go"
  - "**/*.rs"
  - "**/*.py"
  - "**/*.lua"
  - "**/*.ts"
  - "**/*.tsx"
  - "**/*.js"
  - "**/*.jsx"
trigger: glob
globs: "**/*.go, **/*.rs, **/*.py, **/*.lua, **/*.ts, **/*.tsx, **/*.js, **/*.jsx"
---

# Test-Driven Development

- Before adding or changing testable behavior, write a few acceptance tests that
  define "done" as its user or caller would see it, because unit tests can all
  pass while the feature is broken. Run them first and confirm they fail because
  the behavior is missing.
- Add unit tests for the edge cases, boundary conditions and error paths the
  acceptance tests miss, but not for code the change does not touch.
- For a bug fix, the test that reproduces the bug is the acceptance test.
- Before refactoring thinly tested code, add tests that capture its current
  behavior.
- Run the full suite before finishing.
- List the acceptance tests in your summary so the user can review them first.
