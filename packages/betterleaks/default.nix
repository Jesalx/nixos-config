{
  stdenvNoCC,
  lib,
  fetchurl,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "betterleaks";
  version = "2.0.3";

  src = fetchurl {
    url = "https://github.com/betterleaks/betterleaks/releases/download/v${finalAttrs.version}/betterleaks_${finalAttrs.version}_linux_x64.tar.gz";
    hash = "sha256-CDAJBdnFJqGXEneboFCEpzTtn9zGM9pyqOxKcIproqw=";
  };

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    install -Dm755 betterleaks -t "$out/bin"
    runHook postInstall
  '';

  meta = {
    description = "Scan code for secrets";
    homepage = "https://github.com/betterleaks/betterleaks";
    license = lib.licenses.mit;
    platforms = ["x86_64-linux"];
    mainProgram = "betterleaks";
  };
})
