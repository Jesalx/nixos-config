{
  pkgs,
  lib,
  config,
  ...
}: {
  options = {
    theme.enable = lib.mkEnableOption "enables custom theme";
  };
  config = lib.mkIf config.theme.enable {
    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      name = "Numix-Cursor-Light";
      package = pkgs.numix-cursor-theme;
      size = 24;
    };

    gtk.enable = true;
  };
}
