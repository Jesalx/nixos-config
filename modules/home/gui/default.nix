{lib, ...}: {
  imports = [
    ./umbriel.nix
    ./theme.nix
    ./firefox.nix
  ];

  umbriel.enable = lib.mkDefault true;
  theme.enable = lib.mkDefault true;
  firefox.enable = lib.mkDefault true;
}
