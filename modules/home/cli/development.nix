{
  pkgs,
  lib,
  config,
  ...
}: {
  options = {
    development.enable = lib.mkEnableOption "enables additional development tools";
  };
  config = lib.mkIf config.development.enable {
    home.packages = with pkgs; [
      opencode
      codex
      gh
      lsof
      nodejs_22
      python3
      uv
      gcc
      gnumake
      unzip
      curl
      ripgrep
      go-task
      fd
      fzf
      alejandra
      statix
      deadnix
      biome
      stylua
      selene
      actionlint
      shellcheck
      jq
      bat
      terraform
      tflint
      eza
      kubectl
      awscli2
    ];
  };
}
