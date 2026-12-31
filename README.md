# NixOS Configuration

This repository contains my personal Nix configurations for:

- Personal x86 desktop running NixOS
- Shared dotfiles for a Mac that has Nix but no nix-darwin or home-manager

## Installation

### NixOS

To install on a NixOS system:

```bash
git clone git@github.com:Jesalx/nixos-config.git ~/nixos-config
cd ~/nixos-config
```

The committed `hardware-configuration.nix` holds the current desktop's disk UUIDs.
On a new machine or a reformatted disk, replace it before building, or the system
will not boot:

```bash
nixos-generate-config --show-hardware-config > hosts/default/hardware-configuration.nix
```

Generate the config of the coding agents, or they start without the shared
instructions and permissions. Then build and activate:

```bash
nix develop -c task agents:generate
sudo nixos-rebuild switch --flake .#default
```

Nix does not reproduce everything. Set up the items under "Manual state" in
[AGENTS.md](AGENTS.md#manual-state) by hand.

### macOS

Requires Nix with flakes enabled and [Homebrew](https://brew.sh).

```bash
git clone git@github.com:Jesalx/nixos-config.git ~/.config/nixos-config
cd ~/.config/nixos-config
nix develop -c task macos:bootstrap
```

## Next Steps

### SSH Keys

If you haven't already, then you should generate an SSH key pair.

```bash
ssh-keygen -t ed25519 -C "mail@jesal.dev"
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
```

On NixOS, set `signingKey` in `flake.nix` to the new public key.
