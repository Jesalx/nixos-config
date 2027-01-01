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
    go.enable = lib.mkEnableOption "enables Go development tools";
  };
  config = lib.mkIf config.go.enable {
    home.packages = with pkgs; [
      go_1_27
      gopls
      gofumpt
      golangci-lint
      govulncheck
    ];

    home.file.".golangci.yml".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/golangci-lint/config.yml";
  };
}
