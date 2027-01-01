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
---

# Testing

- Before adding or changing testable behavior, write a few acceptance tests that
  define "done" as its user or caller would see it, because unit tests can all
  pass while the feature is broken. Run them first and confirm they fail because
  the behavior is missing.
- Before writing the acceptance tests, list their cases and expected results in a
  short message, then continue without waiting. Stop to ask only if an expected
  result is a guess.
- For a bug fix, the test that reproduces the bug is the acceptance test.
- Before refactoring thinly tested code, add tests that capture its current
  behavior.
- Add unit tests for the edge cases, boundary conditions and error paths the
  acceptance tests miss, but not for code the change does not touch.
- When a rule must hold for all inputs (a round trip, an ordering, agreement with
  a simpler or older implementation), add a property test as well as tests of
  specific cases. Take the rule from the intended behavior, not the new code, and
  include boundary values.
- Run the full suite before finishing.
- List the acceptance tests in your summary so the user can review them first.
