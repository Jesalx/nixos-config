{
  stdenv,
  lib,
  appimageTools,
  fetchurl,
  makeDesktopItem,
}: let
  pname = "helium-browser";
  version = "0.22.5.1";

  architectures = {
    "x86_64-linux" = {
      arch = "x86_64";
      hash = "sha256-l1vGVHSlvx1BDDa50OkUEjy+ZgkwQ8Ho213IaNNiOVU=";
    };
    "aarch64-linux" = {
      arch = "arm64";
      hash = "sha256-RpWm+F7ZUi/hGpvtmKkd8Dn0uzLRE8YVyZLM4z+I5Eo=";
    };
  };

  src = let
    inherit (architectures.${stdenv.hostPlatform.system}) arch hash;
  in
    fetchurl {
      url = "https://github.com/imputnet/helium-linux/releases/download/${version}/helium-${version}-${arch}.AppImage";
      inherit hash;
    };

  desktopItem = makeDesktopItem {
    name = "Helium";
    exec = pname;
    icon = pname;
    desktopName = "Helium";
    genericName = "Web Browser";
    categories = ["Network" "WebBrowser"];
  };
in
  appimageTools.wrapType2 {
    inherit pname version src;

    extraInstallCommands = ''
      mkdir -p $out/share/applications
      install -Dm444 ${desktopItem}/share/applications/* $out/share/applications/
    '';

    meta = {
      description = "A Chromium-based browser focused on privacy";
      homepage = "https://github.com/imputnet/helium-linux";
      platforms = lib.attrNames architectures;
    };
  }
