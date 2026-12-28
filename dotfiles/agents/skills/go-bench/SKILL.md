---
name: go-bench
description: Write, run, and analyze Go benchmarks. Use when the user asks to benchmark Go code, optimize performance, compare benchmark results, or investigate allocations and throughput.
paths:
  - "**/*.go"
  - "**/go.mod"
argument-hint: [description]
allowed-tools: Read, Grep, Glob, Edit, Write, Bash(go test *), Bash(go tool *), Bash(benchstat *)
---

Write, run, and analyze idiomatic Go benchmarks.

Read the code under test and the package's existing benchmarks first, and extend a
benchmark that already covers the target instead of duplicating it. Tie each
optimization you suggest to a benchmark or profile result.

## Writing Benchmarks

- Use `for b.Loop()` as the benchmark loop. Its first call resets the timer, so
  setup before the loop is already excluded and needs no `b.ResetTimer()`.
- `b.RunParallel` does not use `b.Loop()`. Call `b.ResetTimer()` before it when
  setup is expensive.
- Exclude per-iteration setup with `b.StopTimer()` / `b.StartTimer()` only when
  that setup is expensive, because the calls themselves have overhead.
- Use `b.Run` sub-benchmarks to compare sizes or implementations, `b.SetBytes`
  for throughput and `b.ReportMetric` for domain-specific metrics.

## Running Benchmarks

Always use `-run=^$` to skip unit tests. Always use `-benchmem`. Never use
`-race` when benchmarking — it distorts timings.

### Quick run

```bash
go test -bench=BenchmarkName -benchmem -run=^$ ./path/to/package
```

### Statistically rigorous run

Use `-count=N` to collect multiple samples for `benchstat`. Increase
`-benchtime` if results are noisy or the operation is very fast.

```bash
go test -bench=BenchmarkName -benchmem -run=^$ -count=10 ./path/to/package
```

### Testing across CPU counts

```bash
go test -bench=BenchmarkName -benchmem -run=^$ -cpu=1,2,4,8 ./path/to/package
```

## Comparing Results

Always use `benchstat` for before/after comparison. Never eyeball raw numbers.

```bash
go test -bench=BenchmarkName -benchmem -run=^$ -count=N ./pkg > old.txt
# ... make changes ...
go test -bench=BenchmarkName -benchmem -run=^$ -count=N ./pkg > new.txt
benchstat old.txt new.txt
```

Present `benchstat` output to the user. Focus on:

- **sec/op** change and whether it is statistically significant (p-value)
- **allocs/op** and **B/op** changes
- Any regressions, even small ones

## Profiling

When benchmarks alone are not enough to identify the bottleneck:

```bash
go test -bench=BenchmarkName -run=^$ -cpuprofile=cpu.out -memprofile=mem.out ./pkg
go tool pprof -top cpu.out
```

Available profiles: `-cpuprofile`, `-memprofile`, `-blockprofile`, `-mutexprofile`.

## Output

When finished, report:

- Benchmark results (formatted `go test -bench` output)
- Key findings: hotspots, allocation patterns, throughput
- Specific optimization suggestions with code, ordered by expected impact
- If comparing: `benchstat` output with significance analysis
