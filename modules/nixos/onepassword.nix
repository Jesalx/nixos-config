{
  lib,
  config,
  userConfig,
  ...
}: {
  options.onepassword.enable = lib.mkEnableOption "enables the 1Password desktop app";

  config = lib.mkIf config.onepassword.enable {
    programs._1password-gui = {
      enable = true;
      # Lets the login password unlock the app.
      polkitPolicyOwners = [userConfig.user];
      customAllowedBrowsers = ["helium"];
    };

    # 1Password writes this file for the browsers it knows, and Helium is not
    # one of them. Helium also reads Chromium's system-wide directory.
    environment.etc."chromium/native-messaging-hosts/com.1password.1password.json".text = builtins.toJSON {
      name = "com.1password.1password";
      description = "1Password BrowserSupport";
      path = "${config.security.wrapperDir}/1Password-BrowserSupport";
      type = "stdio";
      allowed_origins = ["chrome-extension://aeblfdkhhhdcdjpifhhbdiojplfjncoa/"];
    };
  };
}
