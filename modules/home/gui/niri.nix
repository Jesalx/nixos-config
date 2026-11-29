{
  pkgs,
  lib,
  config,
  ...
}: let
  dotfiles = config.home.homeDirectory + "/nixos-config/dotfiles";
in {
  options = {
    niri.enable = lib.mkEnableOption "enables custom niri config with the noctalia shell";
  };
  config = lib.mkIf config.niri.enable {
    home.packages = with pkgs; [
      noctalia
      xwayland-satellite
    ];

    xdg.configFile."niri/config.kdl".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/niri/config.kdl";
    xdg.configFile.noctalia.source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/noctalia";
  };
}
