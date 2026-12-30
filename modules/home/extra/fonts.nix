{
  pkgs,
  lib,
  config,
  ...
}: {
  options = {
    fonts.enable = lib.mkEnableOption "enables fonts";
  };
  config = lib.mkIf config.fonts.enable {
    fonts.fontconfig = {
      enable = true;
      defaultFonts = {
        monospace = [
          "Kestrel Mono"
          "JetBrainsMono Nerd Font"
        ];
        sansSerif = [
          "Kestrel Sans"
          "Inter"
        ];
      };
    };

    home.packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      inter
    ];
  };
}
