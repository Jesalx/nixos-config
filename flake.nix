{
  description = "Jesal's NixOS configuration flake";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    # Home manager
    home-manager.url = "github:nix-community/home-manager/master";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # NixOS hardware
    hardware.url = "github:NixOS/nixos-hardware/master";

    # Neovim nightly
    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
    neovim-nightly-overlay.inputs.nixpkgs.follows = "nixpkgs";

    # herdr terminal multiplexer (main branch, nixpkgs only has releases; keeps its own pinned nixpkgs)
    herdr.url = "github:herdrdev/herdr";

    # Umbriel compositor
    umbriel.url = "github:noctalia-dev/umbriel";
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    ...
  } @ inputs: let
    inherit (self) outputs;
    userConfig = rec {
      user = "jesal";
      hostName = "nixos";
      gitEmail = "mail@jesal.dev";
      # Public half of ~/.ssh/id_ed25519, which signs commits.
      signingKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPUougIKU9Ps3OSmPjhN0oKSMnmMH9ddnguOa15LeMgz";
      homeDir = "/home/${user}";
      # dotfiles/noctalia/config.toml repeats this path; Nix cannot interpolate into it.
      flakeDir = "${homeDir}/nixos-config";
    };
    overlays = {
      helium = final: _: {
        helium = final.callPackage ./packages/helium {};
      };
      claude-desktop = final: _: {
        claude-desktop = final.callPackage ./packages/claude-desktop {};
      };
      # The commit and pr skills need 2.x for --git-diff, and nixpkgs has 1.x.
      betterleaks = final: _: {
        betterleaks = final.callPackage ./packages/betterleaks {};
      };
      # Tracks Anthropic's latest release instead of waiting for nixpkgs.
      claude-code = _: prev: {
        claude-code = prev.claude-code.override {
          manifest = prev.lib.importJSON ./packages/claude-code/manifest.zst.json;
        };
      };
      # Tracks Google's latest release instead of waiting for nixpkgs.
      antigravity-cli = _: prev: {
        antigravity-cli = prev.antigravity-cli.overrideAttrs (old: {
          passthru = old.passthru // {sources = prev.lib.importJSON ./packages/antigravity-cli/sources.json;};
        });
      };
    };
  in {
    inherit overlays;

    homeModules.default = ./modules/home;

    # Linters for this repo, so every machine and CI run the versions in flake.lock.
    devShells = nixpkgs.lib.genAttrs ["x86_64-linux" "aarch64-darwin"] (system: let
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      default = pkgs.mkShellNoCC {
        packages = with pkgs; [
          actionlint
          alejandra
          deadnix
          go-task
          python3
          ruff
          selene
          shellcheck
          statix
          stylua
          uv
          zsh
        ];
      };
    });

    nixosConfigurations = {
      default = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs outputs userConfig;};
        modules = [./hosts/default/configuration.nix];
      };
    };
  };
}
