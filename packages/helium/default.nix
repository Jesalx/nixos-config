{
  stdenv,
  lib,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  wrapGAppsHook3,
  makeDesktopItem,
  copyDesktopItems,
  alsa-lib,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  glib,
  gtk3,
  gtk4,
  libgbm,
  libGL,
  libpulseaudio,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxrandr,
  nspr,
  nss,
  pango,
  pciutils,
  pipewire,
  speechd-minimal,
  systemdLibs,
  vulkan-loader,
  xdg-utils,
}: let
  pname = "helium-browser";
  version = "0.23.4.1";

  architectures = {
    "x86_64-linux" = {
      arch = "x86_64";
      hash = "sha256-Bez6BMWjKXBGFWr8y3LDli0hCPpG2VZjmeA6dj0/0/o=";
    };
    "aarch64-linux" = {
      arch = "arm64";
      hash = "sha256-OnyFcFCY4c+exTlobpVKfqtKsaY5QC0fG9nlJBC7QQ8=";
    };
  };

  inherit (architectures.${stdenv.hostPlatform.system}) arch hash;
in
  # The plain Linux build rather than the AppImage: the AppImage runs in a
  # bubblewrap sandbox, where 1Password's setgid browser helper loses its group.
  stdenv.mkDerivation {
    inherit pname version;

    src = fetchurl {
      url = "https://github.com/imputnet/helium-linux/releases/download/${version}/helium-${version}-${arch}_linux.tar.xz";
      inherit hash;
    };

    nativeBuildInputs = [
      autoPatchelfHook
      copyDesktopItems
      makeWrapper
      wrapGAppsHook3
    ];

    buildInputs = [
      alsa-lib
      at-spi2-core
      cairo
      cups
      dbus
      expat
      glib
      gtk3
      libgbm
      libx11
      libxcb
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxkbcommon
      libxrandr
      nspr
      nss
      pango
      stdenv.cc.cc.lib
      systemdLibs
    ];

    # Loaded with dlopen(), so autoPatchelf cannot find them itself.
    appendRunpaths = [
      (lib.makeLibraryPath [
        gtk3
        gtk4
        libGL
        libpulseaudio
        libxcursor
        pciutils
        pipewire
        speechd-minimal
        vulkan-loader
      ])
    ];

    desktopItems = [
      (makeDesktopItem {
        name = "Helium";
        exec = "${pname} %U";
        icon = pname;
        desktopName = "Helium";
        genericName = "Web Browser";
        categories = ["Network" "WebBrowser"];
      })
    ];

    dontConfigure = true;
    dontBuild = true;
    dontStrip = true;
    dontWrapGApps = true;

    installPhase = ''
      runHook preInstall

      mkdir -p "$out/opt"
      cp -a . "$out/opt/helium"
      # Unused: a browser automation driver, and Qt theming that needs Qt 5 and 6.
      rm "$out/opt/helium/"{chromedriver,libqt5_shim.so,libqt6_shim.so}
      # The bundled loader does not look for drivers where NixOS keeps them.
      ln -sf ${lib.getLib vulkan-loader}/lib/libvulkan.so.1 "$out/opt/helium/libvulkan.so.1"
      install -Dm444 product_logo_256.png "$out/share/icons/hicolor/256x256/apps/${pname}.png"

      runHook postInstall
    '';

    postFixup = ''
      makeWrapper "$out/opt/helium/helium" "$out/bin/${pname}" \
        "''${gappsWrapperArgs[@]}" \
        --set CHROME_WRAPPER ${pname} \
        --suffix PATH : ${lib.makeBinPath [xdg-utils]}
    '';

    meta = {
      description = "A Chromium-based browser focused on privacy";
      homepage = "https://github.com/imputnet/helium-linux";
      platforms = lib.attrNames architectures;
      mainProgram = pname;
    };
  }
