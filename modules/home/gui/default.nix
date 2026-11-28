{lib, ...}: {
  imports = [
    ./niri.nix
    ./theme.nix
    ./firefox.nix
  ];

  niri.enable = lib.mkDefault true;
  theme.enable = lib.mkDefault true;
  firefox.enable = lib.mkDefault true;
}
