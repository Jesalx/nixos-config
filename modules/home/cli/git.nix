{
  lib,
  config,
  userConfig,
  ...
}: let
  sshKeyPath = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
in {
  options = {
    git.enable = lib.mkEnableOption "enables custom git config";
    lazygit.enable = lib.mkEnableOption "enables custom lazygit config";
  };
  config = lib.mkIf config.git.enable {
    programs.git = {
      enable = true;
      settings = {
        user = {
          name = "Jesal Patel";
          email = userConfig.gitEmail;
          signingkey = sshKeyPath;
        };
        core.editor = "nvim";
        github.user = "jesalx";
        push.autoSetupRemote = true;
        color.ui = "auto";
        init.defaultBranch = "main";

        # Sign commits using ssh key
        commit.gpgsign = true;
        gpg.format = "ssh";
        gpg.ssh.allowedSignersFile = builtins.toFile "allowed_signers" "${userConfig.gitEmail} ${userConfig.signingKey}\n";
      };
    };

    programs.lazygit = lib.mkIf config.lazygit.enable {
      enable = true;
      settings = {
        promptToReturnFromSubprocess = false;
      };
    };
  };
}
