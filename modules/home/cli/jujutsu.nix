{
  pkgs,
  lib,
  config,
  userConfig,
  ...
}: let
  sshKeyPath = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
  dotfiles = "${userConfig.flakeDir}/dotfiles";
in {
  options = {
    jujutsu.enable = lib.mkEnableOption "enables custom jujutsu config";
  };
  config = lib.mkIf config.jujutsu.enable {
    programs.jujutsu = {
      enable = true;
      settings = {
        user = {
          name = "Jesal Patel";
          email = userConfig.gitEmail;
        };

        signing = {
          behavior = "own";
          backend = "ssh";
          key = sshKeyPath;
          backends.ssh.allowed-signers = builtins.toFile "allowed_signers" "${userConfig.gitEmail} ${userConfig.signingKey}\n";
        };
      };
    };

    xdg.configFile."jj/conf.d/shared.toml".source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/jj/shared.toml";

    home.packages = with pkgs; [
      delta
    ];
  };
}
