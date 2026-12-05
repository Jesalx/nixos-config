{lib, ...}: {
  imports = [
    ./umbriel.nix
    ./theme.nix
    ./firefox.nix
    ./steam-vpn-exclude.nix
  ];

  umbriel.enable = lib.mkDefault true;
  theme.enable = lib.mkDefault true;
  firefox.enable = lib.mkDefault true;
  steam-vpn-exclude.enable = lib.mkDefault true;
}
