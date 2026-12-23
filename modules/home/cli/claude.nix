{
  pkgs,
  lib,
  config,
  ...
}: let
  dotfiles = config.home.homeDirectory + "/nixos-config/dotfiles";
in {
  options = {
    claude.enable = lib.mkEnableOption "enables claude code config";
  };
  config = lib.mkIf config.claude.enable {
    home.packages = with pkgs; [
      claude-code
    ];

    home.file = {
      ".claude/agents".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/claude/agents";
      ".claude/hooks".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/claude/hooks";
      ".claude/keybindings.json".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/claude/keybindings.json";
      ".claude/settings.json".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/claude/settings.json";
      ".claude/statusline-command.sh".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/claude/statusline-command.sh";
    };
  };
}
