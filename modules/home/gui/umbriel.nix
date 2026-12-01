{
  pkgs,
  lib,
  config,
  ...
}: let
  dotfiles = config.home.homeDirectory + "/nixos-config/dotfiles";
in {
  options = {
    umbriel.enable = lib.mkEnableOption "enables custom umbriel config with the noctalia shell";
  };
  config = lib.mkIf config.umbriel.enable {
    home.packages = [pkgs.noctalia];

    xdg.configFile."umbriel/config.toml".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/umbriel/config.toml";
    xdg.configFile.noctalia.source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/noctalia";
  };
}
