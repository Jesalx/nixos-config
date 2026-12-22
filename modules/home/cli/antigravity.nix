{
  pkgs,
  lib,
  config,
  ...
}: let
  dotfiles = config.home.homeDirectory + "/nixos-config/dotfiles";
in {
  options = {
    antigravity.enable = lib.mkEnableOption "enables antigravity cli config";
  };
  config = lib.mkIf config.antigravity.enable {
    home.packages = with pkgs; [
      antigravity-cli
    ];

    home.file.".gemini/antigravity-cli/settings.json".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/antigravity/settings.json";
  };
}
