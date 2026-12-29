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

Use red-green-refactor for every change with testable behavior, one behavior
per cycle. Start with a failing acceptance test, then work in cycles until it
passes. Until then, every other test must pass before the next cycle. Do not
write a batch of tests up front.

- **Red**: write the test before the implementation and run it. It must fail
  for the right reason (missing function, wrong value), not a syntax or import
  error. If it passes, find out why before continuing.
- **Green**: write the minimum code that passes, then run the full suite. Leave
  untested edge cases for the next cycle.
- **Refactor**: clean up production and test code with tests passing. Add no
  new behavior.
- **Bug fixes**: start with a test that reproduces the bug.
- **Refactoring existing code**: if coverage is thin, first add
  characterization tests, which should pass immediately.
