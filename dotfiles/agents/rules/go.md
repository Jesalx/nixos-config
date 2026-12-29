---
paths:
  - "**/*.go"
  - "**/go.mod"
  - "**/go.sum"
trigger: glob
globs: "**/*.go, **/go.mod, **/go.sum"
---

# Go Development Preferences

Write simple, idiomatic Go, using the latest language features and standard
library additions. Prefer the standard library and `golang.org/x/` packages.
Never add other external packages unless the user asks for them.

## Errors

- Never discard an error with `_` without a comment explaining why it is safe.
- Match sentinel errors with `errors.Is` and extract error types with
  `errors.AsType`.
- Define a sentinel error when callers need to match it, and a custom error type
  only when they need structured data from it. Otherwise wrap with context.

## Types and Interfaces

- Keep interfaces small and define them at the consumer site, not the provider.
  Do not add one before something needs it.
- Accept interfaces, return concrete types. Return the interface only when the
  type exists solely to implement it.
- Assert interface conformance with `var _ Iface = (*Type)(nil)` only when no
  static conversion already proves it.
- Use string-typed constants for enum values that are serialized or appear in
  external APIs, and `iota` for internal ones. Give an `iota` type a named zero
  value and a `String` method.
- Prefer a named type over a `bool` parameter when the call site would not
  explain itself: `Open(path, ReadOnly)`, not `Open(path, true)`.

## Package Design

- No `utils`, `helpers`, or `common` packages.
- Avoid `init()`. Initialize explicitly from `main` or constructors.
- Route HTTP with `net/http.ServeMux` patterns (`"GET /users/{id}"`).

## Context and Concurrency

- Propagate the caller's context. Do not store it in a struct or replace it with
  `context.Background()` partway down a call chain.
- When work must outlive the request, use `context.WithoutCancel`, which keeps
  the request's values, not a new `context.Background()`. Add a timeout, because
  both drop the request's deadline.
- Report cancellations with `context.Cause(ctx)`, and attach a cause with the
  `*Cause` variants when there is a meaningful reason. If callers match
  `context.Canceled` or `context.DeadlineExceeded`, wrap `ctx.Err()` too, because
  a custom cause may not match them.
- Prefer synchronous functions. Callers can add concurrency but cannot easily
  remove it.
- Make it clear when each goroutine exits, and give long-running ones a way to
  stop.
- Use `errgroup.WithContext` when the first error should cancel the rest, and
  `sync.WaitGroup.Go` when every goroutine should run to completion.

## Logging and Metrics

- Follow the repo's existing logging and metrics setup.
- Keep log messages constant and put the variable parts in structured fields:
  "charge failed" with a `provider` field, not "charge to acme failed".
- Attach the request or trace ID once, through the context or a request-scoped
  logger, not at each call. Pass it on in outbound calls.
- Never log whole request bodies.
- Take metric labels from small, fixed sets such as the route pattern or status
  class, never user IDs, raw URLs or error text. Each new combination creates a
  time series.
- Record latency in a histogram, not as an average, which hides slow requests.
- When a service already exports metrics, cover each new endpoint, job or
  external call with its rate, errors and duration.
