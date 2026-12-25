{
  inputs,
  outputs,
  config,
  lib,
  pkgs,
  userConfig,
  ...
}: {
  imports = [
    inputs.hardware.nixosModules.common-cpu-amd
    inputs.hardware.nixosModules.common-gpu-amd
    inputs.hardware.nixosModules.common-pc
    inputs.hardware.nixosModules.common-pc-ssd
    inputs.home-manager.nixosModules.home-manager

    ../../modules/nixos/default.nix

    ./hardware-configuration.nix
  ];

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernelPackages = pkgs.linuxPackages_latest;
  };

  nixpkgs = {
    overlays = [
      outputs.overlays.helium
      outputs.overlays.claude-desktop
      outputs.overlays.claude-code
      outputs.overlays.antigravity-cli
      inputs.neovim-nightly-overlay.overlays.default
    ];
    config.allowUnfree = true;
    # Zotero bundles this EOL Firefox runtime; drop once nixpkgs updates it.
    config.permittedInsecurePackages = ["firefox-esr-140-bin-unwrapped-140.17.0esr"];
  };

  nix = let
    flakeInputs = lib.filterAttrs (_: lib.isType "flake") inputs;
  in {
    settings = {
      warn-dirty = false;
      experimental-features = ["nix-command" "flakes"];
      flake-registry = "";
      # Declared here because only trusted users can add caches at runtime, and
      # a trusted user is effectively root.
      extra-substituters = ["https://devenv.cachix.org"];
      extra-trusted-public-keys = ["devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="];
    };
    # Opinionated: disable channels
    channel.enable = false;

    optimise = {
      automatic = true;
      dates = ["03:45"];
    };

    # Opinionated: make flake registry and nix path match flake inputs
    registry = lib.mapAttrs (_: flake: {inherit flake;}) flakeInputs;
    nixPath = lib.mapAttrsToList (n: _: "${n}=flake:${n}") flakeInputs;
  };

  time.timeZone = "America/New_York";

  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };

  networking = {
    inherit (userConfig) hostName;
    networkmanager.enable = true;
    iproute2.enable = true;
  };

  users.users = {
    ${userConfig.user} = {
      isNormalUser = true;
      extraGroups = [
        "wheel"
        "networkmanager"
        "audio"
        "gamemode"
      ];
      shell = pkgs.zsh;
    };
  };

  home-manager = {
    backupFileExtension = "backup";
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = {
      inherit inputs outputs userConfig;
    };
    users.${userConfig.user} = ./home.nix;
  };

  services = {
    greetd = {
      enable = true;
      settings.default_session = {
        command = "${lib.getExe pkgs.tuigreet} --time --remember --remember-session --sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";
        user = "greeter";
      };
    };
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
    tailscale.enable = true;
    ivpn.enable = true;
    smartd = {
      enable = true;
      # Repeat warnings, since one sent at boot comes before anyone has logged in
      # to see the notification.
      defaults.monitored = "-a -M always";
      notifications.systembus-notify.enable = true;
    };
    gvfs.enable = true;
    gnome = {
      gnome-keyring.enable = true;
      # On by default with the keyring, and would add a second SSH agent.
      gcr-ssh-agent.enable = false;
    };
  };

  zramSwap.enable = true;

  security.rtkit.enable = true;

  programs = {
    zsh.enable = true;
    nix-ld.enable = true;
  };

  environment.systemPackages = with pkgs; [
    ghostty
    neovim
    curl
    git
    pulseaudio
    ivpn-ui
  ];

  # Rootless containers; dockerCompat provides a `docker` alias for podman.
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    autoPrune.enable = true;
  };

  microcode = {
    enable = true;
  };

  # Allow access to keyboards
  hardware.keyboard = {
    qmk.enable = true;
    zsa.enable = true;
  };

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "24.05";
}
