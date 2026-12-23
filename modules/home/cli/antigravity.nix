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
    home = {
      packages = with pkgs; [
        antigravity-cli
      ];

      file.".gemini/config/agents".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/antigravity/agents";
      file.".gemini/antigravity-cli/keybindings.json".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/antigravity/keybindings.json";
    };
  };
}
