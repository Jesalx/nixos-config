# Python

In each affected project, run:

```sh
uv audit --frozen --no-config
```

- Exit code 1 can mean vulnerabilities or a failure, so read the output.
- It checks versions only, not whether the code reaches the flaw.
