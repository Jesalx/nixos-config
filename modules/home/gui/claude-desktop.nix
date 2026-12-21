{
  pkgs,
  lib,
  config,
  ...
}: {
  options.claude-desktop.enable = lib.mkEnableOption "enables Claude Desktop (official Linux beta)";
  config = lib.mkIf config.claude-desktop.enable {
    home.packages = [pkgs.claude-desktop];
  };
}
