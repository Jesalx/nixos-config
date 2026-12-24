{
  pkgs,
  lib,
  config,
  userConfig,
  ...
}: {
  options = {
    steam.enable = lib.mkEnableOption "enables steam";
  };
  config = lib.mkIf config.steam.enable {
    programs.steam = {
      enable = true;
      remotePlay.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
    };

    programs.gamemode.enable = true;

    environment.systemPackages = with pkgs; [
      protonup-ng
    ];

    environment.sessionVariables = {
      STEAM_EXTRA_COMPAT_TOOLS_PATHS = "${userConfig.homeDir}/.steam/root/compatibilitytools.d";
    };
  };
}
