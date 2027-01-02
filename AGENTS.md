# AGENTS.md

This file provides guidance to coding agents when working with code in this repository.

## Overview

Personal NixOS configuration flake for a single x86 desktop (hostname `nixos`,
Ryzen 7 7800X3D, RX 7900 XTX with 24 GB VRAM, 64 GB RAM). Built with `nixpkgs`
unstable + `home-manager` (as a NixOS module). `task macos:bootstrap` links the
shared `dotfiles/` tree on a Mac that has Nix but no nix-darwin or home-manager.

This repo is public on GitHub: anything committed is published.

## Commands

- `task test`: build the config without activating (NixOS only).
- `task switch`: build and activate (NixOS only).
- `task lint`: the full check suite. Run it before proposing a change is done. Its
  linters come from the flake's dev shell, which CI also uses: run
  `nix develop -c task lint`, or `direnv allow` once to load the shell on `cd`.
  The Neovim tests it runs use the `nvim` on `PATH`. CI calls its `lint:*` subtasks,
  so add new linters there.
- `task agents:generate`: translate the Claude Code config for the other coding agents.
  Run it after a pull or after editing any source listed under Coding agents.
- `task update`: bump custom packages and the flake lockfile, then switch. Use
  `task update:fallback` to build from source if binary substitutes fail.

A flake only sees files git tracks. The build tasks run
`git add --intent-to-add .` first; `task lint` and raw `nix` commands do not.

`hardware-configuration.nix` is machine-generated; do not hand-edit or lint it.

## Architecture

- `flake.nix`: the entry point. Its `userConfig` attrset (`user`, `hostName`,
  `gitEmail`, `signingKey`, `homeDir`, `flakeDir`) reaches every module; read from
  it instead of hardcoding usernames or paths.
- `hosts/default/`: the one host.
- `modules/nixos/`: system-level config.
- `modules/home/`: home-manager config, split into `cli/`, `gui/`, `extra/`.
- `dotfiles/`: config for other programs, including the scripts they call.
- `tools/`: standalone programs that belong to this repo.

### Module pattern

Every leaf module defines a top-level `<name>.enable` option and gates its body
on it. Note options live at the config root (e.g. `go.enable`), NOT under
`programs`/`services`:

```nix
{ pkgs, lib, config, ... }: {
  options.go.enable = lib.mkEnableOption "enables Go development tools";
  config = lib.mkIf config.go.enable {
    home.packages = with pkgs; [ go_1_27 gopls ];
  };
}
```

To add a module, create the file with its `enable` option, then add both an
import and a `<name>.enable = lib.mkDefault true;` line to the sibling
`default.nix`.

### Dotfiles are symlinked, not copied

Configs under `dotfiles/` are linked into `$HOME` with
`config.lib.file.mkOutOfStoreSymlink` (see `modules/home/cli/neovim.nix`), and
`dotfiles/zsh/.zshrc` is sourced by the Home Manager `~/.zshrc`. Edits to them
take effect without a rebuild. Prefer this pattern for editor/tool configs you
iterate on frequently. `task macos:bootstrap` repeats the links that apply on
macOS, so change both.

`dotfiles/jj/shared.toml` holds the `jj` settings every machine shares. Identity and
signing go in `~/.config/jj/config.toml`, which `modules/home/cli/jujutsu.nix`
generates on NixOS and which is kept by hand on macOS.

### Repo sync

`tools/repo-sync/repo-sync.sh` keeps the default branch of every repo in
`~/Developer`, and of this one, current, every 15 minutes.
`modules/home/cli/repo-sync.nix` schedules it on NixOS and
`tools/repo-sync/dev.jesal.repo-sync.plist` on macOS, so change both.
`task repo-sync:pause` and `task repo-sync:resume` work on both: they create and remove
`~/.config/repo-sync/paused`, which the script checks at the start of each run.
To leave a repo out on one machine, add its absolute path as a line in
`~/.config/repo-sync/skip`. Entries that match no repo are logged.

This repo's dotfiles are live, so whatever lands on `main` reaches every idle checkout
within 15 minutes. Changes to Nix modules still need `task switch`, and new links or
plist changes `task macos:bootstrap`.

### Coding agents

`dotfiles/claude/` is the source for every tool. It mirrors `~/.claude`, and Claude Code
reads it through links, so edits apply at once. `tools/agent-sync/generate.py` translates
it for Codex, Antigravity and opencode into `dotfiles/generated/`, which git ignores
because it holds absolute paths and can include private skills and agents. Edit the sources, never
the output:

- `CLAUDE.md` and `rules/`: the generated `AGENTS.md` inlines the universal rules and
  lists the others by glob, because Codex cannot scope a rule to files and Antigravity
  1.6.2 does not load one that is.
- `skills/`: copied to `generated/skills`, which the other tools read through
  `~/.agents/skills`. The copies of request-only skills get the `agents/openai.yaml`
  that stops Codex from invoking them.
- `agents/`: subagents. Opencode gets none.
- `permissions.deny` and `permissions.ask` in `settings.json`. The shared `PreToolUse`
  hook, `tools/agent-sync/guard.py`, reads every deny from that file directly, because
  the tools' own permissions cannot express all of them.

`dotfiles/antigravity/` holds what only Antigravity needs.

Other notes:

- Git ignores new skills and subagents, so that a private one is not published by
  accident. To publish one, add it to the list in `.gitignore`.
- In Codex, approve the guard hook once with `/hooks`. Until then Codex skips it, and
  nothing blocks reads of `~/.ssh`, which the sandbox allows so that `jj` can sign.
- Forked skills run in the `lean` subagent, except `security-audit`, which runs in
  `security-reviewer`.
- The `commit` and `pr` skills scan for secrets with `betterleaks` and stop if it is
  missing. They need 2.x for `--git-diff`.
- To add a language to the `security-audit` skill, add a file to its `scanners/` directory,
  and the scanner to the Nix modules and `task macos:bootstrap`.
- In `dotfiles/claude/settings.json`:
  - Keep `"$defaults"` in every `autoMode` list, or the built-in rules are lost.
  - Reserve `permissions.ask` for rare, hard-to-undo actions.
  - Every machine shares this file, so name no organization, host or account in it.
  - Some `permissions.deny` patterns back up `autoMode.hard_deny` rules on purpose.
  - `sandbox` allows most things and protects a short list, so that new tools need no entry.
    It omits `enabled` until it is tested on NixOS.
    - `denyWrite` holds the main files and folders whose contents run later, such as shell
      startup files, folders on `PATH` and login items. It is kept short on purpose.
    - `allowedDomains` holds only the hosts used all the time, because auto mode reviews
      others per command. Keep out broad cloud wildcards, where anyone can host a bucket.
    - On macOS, `Read` denies also bind the programs Claude runs, so one that opens `.env`
      fails. Use `direnv` to pass those values. `allowRead` reopens only the `gh` login file
      and public SSH keys, so that `jj` can sign through the SSH agent. Add cloud credentials
      only when a script needs them. Those for AWS, gcloud and Terraform must go in this
      file, because Claude Code ignores them in project settings.
    - `excludedCommands` holds tools that need SSH, which the sandbox blocks, and the cloud
      CLIs. Keep `curl` out of it, where it would bypass `allowedDomains`.
  - `herdr integration install claude` rewrites the `SessionStart` hook with an
    absolute home path. Restore it to
    `bash ~/.claude/hooks/herdr-agent-state.sh session`.
- `dotfiles/antigravity/settings.base.json` holds the settings and `ask` rules that only
  Antigravity needs. The generator adds Claude's rules to it. The `agy` alias passes the
  result with `--settings`, which overrides the untracked
  `~/.gemini/antigravity-cli/settings.json` key by key (arrays are replaced). Keep
  machine-local keys such as `trustedWorkspaces` out of the repo. Launching `agy`
  without the alias skips the shared permissions.
- The `codex` function in `.zshrc` selects the generated `shared` profile. Launching
  Codex without it skips the denied reads.
- `agy` rewrites the linked `dotfiles/antigravity/keybindings.json` at launch, filling
  in every default shortcut. Those diffs are expected.

### Desktop session

The desktop is the Umbriel compositor with the `noctalia` shell. Validate their
configs with `umbriel config validate` and `noctalia config validate`. Settings
changed in Noctalia's UI override the repo file, see the header of
`dotfiles/noctalia/config.toml`.

Steam runs outside the IVPN tunnel. The Umbriel autostart entry and
`modules/home/gui/steam-vpn-exclude.nix` both launch it with `ivpn exclude`, so
keep them in step.

### Secrets stay out of the flake

`.gitignore` cannot hide a value from the build, because a flake only sees
git-tracked files. Secrets therefore live in untracked files outside the repo,
with only the non-secret settings declared in Nix. `modules/nixos/dns.nix` is the
example; its untracked file is listed under Manual state.

### Manual state

Nix does not reproduce these, so set them up by hand on a new install:

- `/etc/systemd/resolved.conf.d/50-moddns.conf` (back it up separately).
- IVPN daemon state, set with the `ivpn` CLI: login, `autoconnect -on_launch` and
  `splittun -on`.
- `herdr plugin install persiyanov/herdr-reviewr` (`task macos:bootstrap` does
  this on macOS).

### Custom packages

`packages/<name>/` holds packages that are not in nixpkgs, or that track upstream
faster than nixpkgs does. To add one, define an overlay in `flake.nix` and list it
in `nixpkgs.overlays` in `configuration.nix`. If it tracks upstream releases, put
an `update.sh` beside it and call that from `task update:packages`. Updating only
the flake lock (e.g. `nh os switch -u`) leaves these packages at their recorded
versions.

`claude-code` and `antigravity-cli` hold only release metadata that overrides the
nixpkgs derivation.
