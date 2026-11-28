{
  pkgs,
  lib,
  config,
  ...
}: {
  options = {
    niri.enable = lib.mkEnableOption "enables niri";
  };
  config = lib.mkIf config.niri.enable {
    programs.niri.enable = true;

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

    xdg.portal.enable = true;
    # Niri screencasting goes through the GNOME portal.
    xdg.portal.extraPortals = [pkgs.xdg-desktop-portal-gnome pkgs.xdg-desktop-portal-gtk];

    environment.systemPackages = with pkgs; [
      libnotify
      wl-clipboard
    ];

    environment.sessionVariables.NIXOS_OZONE_WL = "1";
  };
}
