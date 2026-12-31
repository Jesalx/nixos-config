{
  pkgs,
  lib,
  config,
  userConfig,
  ...
}: let
  dotfiles = "${userConfig.flakeDir}/dotfiles";
in {
  options = {
    codex.enable = lib.mkEnableOption "enables codex config";
  };
  config = lib.mkIf config.codex.enable {
    home.packages = with pkgs; [
      codex
    ];

    # Codex writes its own state to config.toml and rules/default.rules, so neither
    # is linked. The `codex` function in .zshrc selects the shared profile.
    home.file = {
      ".codex/agents".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/generated/codex/agents";
      ".codex/hooks.json".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/generated/codex/hooks.json";
      ".codex/rules/shared.rules".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/generated/codex/shared.rules";
      ".codex/shared.config.toml".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/generated/codex/shared.config.toml";
    };
  };
}
