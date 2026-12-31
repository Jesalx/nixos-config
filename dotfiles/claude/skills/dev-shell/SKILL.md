---
name: dev-shell
description: Create or extend a Nix dev shell, loaded by direnv, with the tools a project needs. Only invoke when the user explicitly asks for a dev shell.
disable-model-invocation: true
argument-hint: [tools or stack, if the project is empty]
---

Give the current project a Nix dev shell with the toolchains and system libraries it
needs. Leave language packages to the project's own package manager. If the project
is empty and the user named no stack, ask.

- Extend an existing `flake.nix` or `shell.nix`. Do not convert one to the other.
- Otherwise, write a plain `flake.nix` with no helper libraries, on
  `nixos-unstable`, for `x86_64-linux`, `aarch64-linux` and `aarch64-darwin`. Leave
  out `x86_64-darwin`, which nixpkgs no longer supports. Put `use flake` in `.envrc`
  and add `.direnv/` to `.gitignore`.
- In a repo the user does not own, write a `shell.nix` and an `.envrc` with
  `use nix`. List both and `.direnv/` in `.git/info/exclude`, not `.gitignore`. A
  flake must be tracked by git, so it is easy to commit by accident. Import nixpkgs
  with `fetchTarball "https://github.com/NixOS/nixpkgs/archive/<commit>.tar.gz"`, not
  `<nixpkgs>`, which is missing on a machine without channels. Get the commit from
  `git ls-remote https://github.com/NixOS/nixpkgs nixos-unstable`.
- Set `GOTOOLCHAIN = "local"` for Go and `UV_PYTHON_DOWNLOADS = "never"` for uv, so
  that neither downloads its own toolchain.
- Run `direnv allow` only if you wrote the whole `.envrc`. It lets the file run
  code, so otherwise ask the user to review the file and run it.

After writing or changing a flake, run `nix flake check --no-build --all-systems`. Add
a tool that some systems lack only on the systems that have it.

Finish by running the project's build or tests with `nix develop -c`, or
`nix-shell --run` for a `shell.nix`. Add what is missing until they pass, and report
any failure that the shell did not cause.
