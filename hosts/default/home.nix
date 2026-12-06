{
  outputs,
  pkgs,
  userConfig,
  ...
}: {
  imports = [outputs.homeModules.default];

  home = {
    username = userConfig.user;
    homeDirectory = "/home/${userConfig.user}";
    packages = with pkgs; [
      nautilus
      zathura
      mpv
      # TODO: remove this override and use plain `discord` once nixpkgs#596428
      # (merged to master 2026-12-02) reaches nixos-unstable. Check with:
      # gh api repos/NixOS/nixpkgs/compare/nixos-unstable...7bdf9f80aae7d213a657a1ff4601c12a9c57a143 --jq .status
      # ("identical" or "behind" means it has landed.)
      # It makes Discord 1.0.170+ load the staged modules via build_info.json.
      (discord.override {
        unwrappedDiscord = discord.unwrappedDiscord.overrideAttrs (old: {
          nativeBuildInputs = old.nativeBuildInputs ++ [jq];
          postInstall =
            (old.postInstall or "")
            + ''
              app=$out/opt/Discord
              jq --arg root "$app/modules" '. + { disableUpdater: true, localModulesRoot: $root }' \
                "$app/resources/build_info.json" > build_info.json
              install -m444 build_info.json "$app/resources/build_info.json"
            '';
        });
      })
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
