{
  pkgs,
  lib,
  config,
  ...
}: {
  options = {
    antigravity.enable = lib.mkEnableOption "enables antigravity cli config";
  };
  config = lib.mkIf config.antigravity.enable {
    home.packages = with pkgs; [
      antigravity-cli
    ];
  };
}
