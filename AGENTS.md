# AGENTS.md

This file provides guidance to coding agents when working with code in this repository.

## Overview

Personal NixOS configuration flake for a single x86 desktop (hostname `nixos`,
AMD CPU/GPU, Umbriel/Wayland desktop). Built with `nixpkgs` unstable +
`home-manager` (as a NixOS module). A shared `dotfiles/` tree also supports
bootstrapping a bare macOS machine without Nix.

## Machine specs

- CPU: AMD Ryzen 7 7800X3D (8 cores / 16 threads, AVX-512)
- GPU: AMD Radeon RX 7900 XTX, 24 GB VRAM (Vulkan/RADV)
- RAM: 64 GB DDR5
- Disk: 2 TB NVMe

## Commands

This repo uses [Task](https://taskfile.dev) (`task <name>`); the build tasks
(`test`, `switch`, `update`, `update:fallback`) depend on an internal `track` task
that runs `git add --intent-to-add .`, because a flake only sees files git tracks.

- `task test` — build the config without activating (`nh os build`).
- `task switch` — build and activate (`nh os switch`).
- `task update` — bump custom packages (`task update:packages`), update the
  flake lockfile and switch (`nh os switch -u`).
  Use `task update:fallback` if binary substitutes fail and you need to build
  from source.
- `task lint` — the full check suite (run before proposing a change is done):
  `alejandra --check`, `statix check`, `deadnix --fail`, `stylua --check` and
  `selene` (over `dotfiles/nvim`), `actionlint`, and `nix flake check --no-build`.
  `hosts/default/hardware-configuration.nix` is excluded from statix/deadnix.
- `task clean` — garbage-collect old generations.

`hardware-configuration.nix` is machine-generated; do not hand-edit or lint it.
Raw equivalents: `nixos-rebuild switch --flake .#default` or `nh os switch`.

## Architecture

`flake.nix` is the single entry point. It defines:
- `userConfig` — a small attrset (`user`, `hostName`, `gitEmail`)
  threaded to every module via `specialArgs` / `extraSpecialArgs`, so hardcoded
  usernames/paths should instead read from `userConfig`.
- `overlays.helium` — exposes `packages/helium` as `pkgs.helium`.
- `homeModules.default = ./modules/home` — the home-manager module tree, imported
  by `hosts/default/home.nix` via `outputs.homeModules.default`.
- `nixosConfigurations.default` — the one host, built from
  `hosts/default/configuration.nix`.

Two module trees, same conventions:
- `modules/nixos/` — system-level config, imported by `configuration.nix`, which
  also wires home-manager in as a NixOS module (`useGlobalPkgs`,
  `useUserPackages`).
- `modules/home/` — home-manager config, split into `cli/`, `gui/`, `extra/`.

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

Each directory's `default.nix` imports its leaf modules and turns them on with
`<name>.enable = lib.mkDefault true;`. To add a module: create the file with its
`enable` option, then add both an import and a `mkDefault` line to the sibling
`default.nix`.

### Dotfiles are symlinked, not copied

Configs under `dotfiles/` (nvim, agents, claude, herdr, umbriel, noctalia) are linked
into `$HOME` with `config.lib.file.mkOutOfStoreSymlink` (see
`modules/home/cli/neovim.nix`, `claude.nix`). `dotfiles/zsh/.zshrc` is sourced by
the Home Manager `~/.zshrc` instead (`zsh.nix`). Edits to those files take effect
immediately without a rebuild, since both routes read the working tree rather than
the Nix store. Prefer this pattern for editor/tool configs you iterate on frequently.

### Coding agents

`dotfiles/agents/` holds what Claude Code, Antigravity, Codex and opencode share:
global instructions (`AGENTS.md`), Agent Skills (`skills/`) and rules (`rules/`,
read by Claude Code and Antigravity only). `modules/home/cli/agents.nix` links them
to each tool's path; `task macos:bootstrap` repeats those links, so change both.
Each rule carries frontmatter for both tools, see `dotfiles/agents/rules/rules.md`.

`dotfiles/claude/` holds only what is specific to Claude Code: settings, hooks,
status line and subagents, which have no shared format. Forked skills run in the
`lean` subagent, defined once per tool in `dotfiles/claude/agents/` and
`dotfiles/antigravity/agents/`; keep the two bodies the same.
In its `settings.json`, keep `"$defaults"` in every `autoMode` list, or the
built-in rules are lost. Reserve `permissions.ask` for rare, hard-to-undo actions.
Every machine shares this file, so name no organization, host or account in it.
Some `permissions.deny` patterns back up `autoMode.hard_deny` rules on purpose.
`dotfiles/antigravity/settings.json` holds Antigravity's settings and permissions,
maintained separately from Claude Code's. It is not linked: the `agy` alias in
`dotfiles/zsh/.zshrc` passes it with `--settings`, which overrides the untracked
`~/.gemini/antigravity-cli/settings.json` key by key (arrays are replaced). The
CLI saves machine-local state such as `trustedWorkspaces` to the untracked file,
so keep that key out of the repo. Launching `agy` without the alias (scripts,
editors) skips the shared permissions.

### Terminal multiplexer

herdr replaced tmux. It is not in nixpkgs, so it is the `herdr` flake input
(its own pinned nixpkgs), installed by `modules/home/cli/herdr.nix`, with config
in `dotfiles/herdr/config.toml`. `dotfiles/zsh/.zshrc` starts the server,
ensures a `default` workspace and attaches `herdr` for interactive shells
outside herdr (`$HERDR_ENV`). The CLI's `workspace focus` is global to all
attached terminals, so scripts must not call it on terminal startup.
`herdr integration install claude` writes `dotfiles/claude/hooks/herdr-agent-state.sh`
and a `SessionStart` hook in `dotfiles/claude/settings.json` with an absolute
home path. Keep that entry as `bash ~/.claude/hooks/herdr-agent-state.sh session`
so the shared settings work under any username; re-check it after reinstalling.
The `herdr-reviewr` plugin (diff review pane, `prefix+a`) is not managed by Nix.
`task macos:bootstrap` installs it; on NixOS run
`herdr plugin install persiyanov/herdr-reviewr` once. Its settings are in
`dotfiles/herdr/reviewr.toml`.

### Desktop session

The desktop is the Umbriel compositor (`umbriel` flake input, dwindle layout)
with the `noctalia` shell, which provides the bar,
launcher, notifications, wallpaper, lock and idle handling. tuigreet lists
sessions via `--sessions`. The Umbriel config is `dotfiles/umbriel/config.toml`
(symlinked, validate with `umbriel config validate`). Do not set
`inputs.umbriel.inputs.nixpkgs.follows`, it breaks the noctalia cachix cache. Noctalia's config is
`dotfiles/noctalia/config.toml` (symlinked to `~/.config/noctalia`, validate with
`noctalia config validate`). Settings changed in its UI go to
`~/.local/state/noctalia/settings.toml`, which overrides the repo file, so copy
anything worth keeping into `config.toml` and delete it from the state file.

Steam runs outside the IVPN tunnel: Umbriel autostarts `ivpn exclude steam`, and
`modules/home/gui/steam-vpn-exclude.nix` rewrites its desktop entry to match.
IVPN login, `autoconnect -on_launch` and `splittun -on` are daemon state set by
hand with the `ivpn` CLI.

### Secrets stay out of the flake

This repo is public (GitHub + GitLab). Anything committed is published, and a
flake can only see git-tracked files, so `.gitignore` is not a way to hide a
value from the build. Secrets therefore live in untracked files outside the
repo, with only the non-secret settings declared in Nix.

`modules/nixos/dns.nix` is the working example: it declares systemd-resolved and
DNS-over-TLS, while the upstream resolver (which embeds a per-profile modDNS
identifier) sits in `/etc/systemd/resolved.conf.d/50-moddns.conf`, maintained by
hand. Do not inline that value here. Note such files are not reproducible and
must be backed up separately.

### Custom packages

`packages/<name>/default.nix` holds derivations for things not in nixpkgs (e.g.
the Helium browser AppImage). Surface them to the system through an overlay in
`flake.nix` and the `nixpkgs.overlays` list in `configuration.nix`. Each package
that tracks upstream releases has an `update.sh` beside it, called
from `task update:packages`; add new ones there.

`packages/claude-desktop` repacks Anthropic's official Linux `.deb` (vendored from
poeck/claude-desktop-nix-flake). It patches `app.asar` with `perl`, which fails
the build when Anthropic changes that code. An update can also add shared
library dependencies (`pipewire` did), which `auto-patchelf` reports at build time.

`packages/claude-code` holds only a release manifest. The `claude-code` overlay
passes it to the nixpkgs derivation's `manifest` argument, so Claude Code tracks
Anthropic's `latest` channel instead of nixpkgs. Updating only the flake lock
(e.g. `nh os switch -u` without `task update`) leaves Claude Code at the
manifest's version.

`packages/antigravity-cli` works the same way: its `sources.json` replaces the one
in the nixpkgs derivation, so the CLI tracks Google's `latest` channel.

### Local LLM

`modules/home/cli/llama-cpp.nix` installs `llama-cpp-vulkan` and defines the
`qwen` alias (Unsloth UD-Q4_K_XL, 256K context, 8-bit KV cache, no MTP). Model
weights come from Hugging Face on first run via `-hf` into `~/.cache/huggingface`.
The alias also passes `--ple` with the 41 GB BF16 engram table, which is downloaded
by hand to `~/.local/share/llama.cpp/` from
`https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/engram/Qwen4-35B-A3B-engram-BF16.gguf_file`
(verify against the sha256 listed by the Hugging Face API). Like the DNS file above,
it is not reproducible by Nix; the alias fails fast if the file is missing.
