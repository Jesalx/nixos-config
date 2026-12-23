{
  pkgs,
  lib,
  config,
  inputs,
  ...
}: let
  dotfiles = config.home.homeDirectory + "/nixos-config/dotfiles";
in {
  options = {
    herdr.enable = lib.mkEnableOption "enables herdr terminal multiplexer";
  };
  config = lib.mkIf config.herdr.enable {
    home.packages = [inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default];

    xdg.configFile = {
      "herdr/config.toml".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/herdr/config.toml";
      "herdr/reviewr.sh".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/herdr/reviewr.sh";
      "herdr/sessionizer.sh".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/herdr/sessionizer.sh";
      "herdr/plugins/config/persiyanov.reviewr/config.toml".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/herdr/reviewr.toml";
    };
  };
}
