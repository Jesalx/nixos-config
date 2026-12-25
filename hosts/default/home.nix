{
  outputs,
  pkgs,
  userConfig,
  ...
}: {
  imports = [outputs.homeModules.default];

  home = {
    username = userConfig.user;
    homeDirectory = userConfig.homeDir;
    packages = with pkgs; [
      nautilus
      zathura
      mpv
      discord
      slack
      obsidian
      pandoc
      helium
    ];
    sessionPath = ["$HOME/.cargo/bin"];
    # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
    stateVersion = "26.05";
  };

  # Nicely reload system units when changing configs
  systemd.user.startServices = "sd-switch";

  # IVPN's own autostart entry launches bare Electron, which crashes. Umbriel
  # starts IVPN instead.
  xdg.configFile."autostart/electron.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=electron
    Hidden=true
  '';

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "x-scheme-handler/http" = ["Helium.desktop"];
      "x-scheme-handler/https" = ["Helium.desktop"];
      "text/html" = ["Helium.desktop"];
      "image/*" = ["firefox.desktop"];
      "application/pdf" = ["zathura.desktop"];
      "video/*" = ["mpv.desktop"];
    };
  };

  programs = {
    home-manager.enable = true;
    git.enable = true;
  };
}
