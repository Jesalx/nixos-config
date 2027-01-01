# Rust

For each affected workspace, run:

```sh
cd / && cargo audit --file <absolute path to workspace root>/Cargo.lock
```

- Never run it from inside the repo, whose Cargo config could then run code or write files.
- Exit code 1 can mean vulnerabilities or a failure, so read the output.
- It checks versions only, not whether the code reaches the flaw.
