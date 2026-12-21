{
  pkgs,
  lib,
  config,
  ...
}: {
  options.zotero.enable = lib.mkEnableOption "enables Zotero reference manager";
  config = lib.mkIf config.zotero.enable {
    home.packages = [pkgs.zotero];
  };
}
