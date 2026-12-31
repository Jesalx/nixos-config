{
  lib,
  config,
  pkgs,
  userConfig,
  ...
}: let
  dotfiles = "${userConfig.flakeDir}/dotfiles";
in {
  options = {
    repo-sync.enable = lib.mkEnableOption "keeps local repos in sync with their remotes";
  };
  config = lib.mkIf config.repo-sync.enable {
    # macOS runs the same script from dotfiles/repo-sync/dev.jesal.repo-sync.plist.
    systemd.user.services.repo-sync = {
      Unit.Description = "Sync the default branch of local repos";
      Service = {
        Type = "oneshot";
        Environment = "PATH=${lib.makeBinPath [
          pkgs.coreutils
          pkgs.gnused
          pkgs.openssh
          config.programs.git.package
          config.programs.jujutsu.package
        ]}";
        ExecStart = "${pkgs.runtimeShell} ${dotfiles}/repo-sync/repo-sync.sh ${config.home.homeDirectory}/Developer";
        TimeoutStartSec = "10min";
      };
    };
    systemd.user.timers.repo-sync = {
      Unit.Description = "Sync local repos every 15 minutes";
      Timer = {
        OnCalendar = "*:0/15";
        Persistent = true;
      };
      Install.WantedBy = ["timers.target"];
    };
  };
}
