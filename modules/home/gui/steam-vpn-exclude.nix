{
  pkgs,
  lib,
  config,
  osConfig,
  ...
}: {
  options.steam-vpn-exclude.enable = lib.mkEnableOption "launches Steam outside the IVPN tunnel";

  config = lib.mkIf config.steam-vpn-exclude.enable {
    # A user data entry shadows the system one, so launcher and steam:// starts are excluded too.
    xdg.dataFile."applications/steam.desktop".source = pkgs.runCommand "steam-vpn-exclude.desktop" {} ''
      substitute ${osConfig.programs.steam.package}/share/applications/steam.desktop $out \
        --replace-fail "Exec=steam" "Exec=ivpn exclude steam"
    '';
  };
}
