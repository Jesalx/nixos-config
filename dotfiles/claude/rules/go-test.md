---
paths:
  - "**/*.go"
---

# Go Testing Preferences

## Tests Are the Specification

- **Existing test expectations are authoritative.** Never modify assertions
  without explicit user confirmation that the behavioral contract has changed.
  When a test fails, fix the implementation without asking. If the assertion
  itself looks wrong, present the details (which test, expected vs actual, and
  why) and let the user decide. Structural refactors (e.g. converting to
  table-driven) are always fine.

## Style

- Use table-driven tests as the default pattern: named struct cases and
  `t.Run` subtests.
- Match errors with `errors.Is`/`errors.AsType`, not substring checks against
  `err.Error()`. Error strings are not a contract.
- Use `t.Parallel()` in tests and subtests where safe.
- Use `t.Context()` instead of `context.Background()` in tests that need a
  context. It is canceled before `t.Cleanup` functions run, so cleanup that needs
  a live context must create its own.
- Prefer `t.Cleanup` over `defer` in tests. It runs at test end, so helpers
  can register their own teardown.
- Prefer real implementations (in-memory stores, temp dirs, `httptest.NewServer`)
  over mocks. Only mock at true external boundaries.
- Always run tests with `-race`.
- Use `cmp.Diff` (`github.com/google/go-cmp/cmp`) for comparing structs and
  complex types where the module already depends on it. It produces readable
  diffs in failure output. Do not add the dependency for this.
- Use `t.Fatalf` when a failure would cause subsequent lines to panic, `t.Errorf`
  otherwise to continue collecting failures.

## Benchmarks

- Benchmark before optimizing, with `for b.Loop()` as the benchmark loop.
- Run benchmarks with `-run='^$' -benchmem` and without `-race`, which distorts
  timings.
- To compare versions, run each with `-count=10` and compare them with
  `benchstat`. Do not claim a speedup it does not report as significant.

## Test Helpers and `testing.TB`

- Test helpers must call `tb.Helper()` as their first line so failures report
  the caller's location.
- Accept `testing.TB` instead of `*testing.T` in helpers that only use shared
  methods (`Helper`, `Fatal`, `Cleanup`, `TempDir`, etc.). This makes helpers
  reusable across tests, benchmarks, and fuzz functions. Narrow to the concrete
  type only when you need type-specific methods (`t.Run`, `b.ResetTimer`).

## Test Fixtures and `testdata/`

- Store test fixtures, sample inputs, and golden files in a `testdata/`
  directory within the package. Reference them with relative paths
  (`"testdata/input.json"`).
- For script-style or integration tests with multiple related files per case,
  use `txtar` (`golang.org/x/tools/txtar`) to pack them into one archive.

## Golden File Tests

- Use golden files when the output under test is large, complex, or most
  readable as a whole (formatted text, serialized data, code generation output).
- Define a package-level flag for regeneration:
  `var update = flag.Bool("update", false, "update golden files")`
- Write to the golden file when `-update` is set, then read and compare.
  Include a re-run hint in failure messages.
- Derive golden file paths from `t.Name()` so subtests each get their own file
  (e.g. `filepath.Join("testdata", t.Name()+".golden")`).
- Commit golden files to version control. Diffs in review are the point.

## Property Tests

- Use `pgregory.net/rapid` for property tests: `rapid.Check` with `Draw`, and
  `t.Repeat` to compare a stateful type with a simple model. Adding it as a test
  dependency is approved.
- Turn each failure it finds into an ordinary test case instead of committing
  `testdata/rapid`. Those files can stop working when the test changes.
- Do not use `testing/quick`. It is frozen and does not shrink failures.

## Other Test Kinds

- Use `testing/synctest` for time-dependent code. `synctest.Test` gives every
  goroutine in the bubble a virtual clock, so timeouts, tickers, and
  scheduling can be tested deterministically without real sleeps.
- Write `FuzzXxx` targets for parsers and anything accepting untrusted input. Run
  each new or changed target briefly with `-fuzz` and `-fuzztime=30s`.
- Add `ExampleXxx` functions for exported API where a short usage snippet
  clarifies intent. End them with an `// Output:` comment, or they compile but
  never run.
