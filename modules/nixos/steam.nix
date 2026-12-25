{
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

    # Proton uses /dev/ntsync when present, but nothing loads the module on demand.
    boot.kernelModules = ["ntsync"];

    environment.sessionVariables = {
      STEAM_EXTRA_COMPAT_TOOLS_PATHS = "${userConfig.homeDir}/.steam/root/compatibilitytools.d";
    };
  };
}
