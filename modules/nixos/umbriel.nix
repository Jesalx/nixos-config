{
  pkgs,
  lib,
  config,
  inputs,
  ...
}: {
  imports = [inputs.umbriel.nixosModules.default];

  options = {
    umbriel.enable = lib.mkEnableOption "enables umbriel";
  };
  config = lib.mkIf config.umbriel.enable {
    programs.umbriel.enable = true;

    # Prebuilt umbriel binaries. The flake input must not follow our nixpkgs
    # or the cache will not match.
    nix.settings = {
      extra-substituters = ["https://noctalia.cachix.org"];
      extra-trusted-public-keys = ["noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="];
    };

    security.polkit.enable = true;

    systemd.user.services.polkit-gnome-authentication-agent-1 = {
      description = "polkit-gnome-authentication-agent-1";
      wantedBy = ["graphical-session.target"];
      wants = ["graphical-session.target"];
      after = ["graphical-session.target"];
      serviceConfig = {
        Type = "simple";
        ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
        Restart = "on-failure";
        RestartSec = 1;
        TimeoutStopSec = 10;
      };
    };

    # The umbriel module installs xdg-desktop-portal-umbriel for screencasting.
    xdg.portal.enable = true;
    xdg.portal.extraPortals = [pkgs.xdg-desktop-portal-gtk];

    environment.systemPackages = with pkgs; [
      libnotify
      wl-clipboard
    ];

    environment.sessionVariables.NIXOS_OZONE_WL = "1";
  };
}
