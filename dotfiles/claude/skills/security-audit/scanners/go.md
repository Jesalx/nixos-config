# Go

In each affected module, run both:

```sh
govulncheck -show traces ./...
GOOS=linux govulncheck -show traces ./...
```

- Each run covers only code that builds for its platform. Skip the second on Linux.
- Exit code 3 means it found vulnerabilities that the code reaches. Any other non-zero code
  is a failure.
