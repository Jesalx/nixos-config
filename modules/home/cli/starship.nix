{
  lib,
  config,
  userConfig,
  ...
}: let
  dotfiles = "${userConfig.flakeDir}/dotfiles";
in {
  options = {
    starship.enable = lib.mkEnableOption "enables custom starship config";
  };
  config = lib.mkIf config.starship.enable {
    programs.starship.enable = true;

    xdg.configFile."starship.toml".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/starship/starship.toml";
  };
}
