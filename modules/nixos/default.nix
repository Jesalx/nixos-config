{
  pkgs,
  lib,
  ...
}: {
  imports = [
    ./umbriel.nix
    ./steam.nix
    ./nh.nix
    ./microcode.nix
    ./dns.nix
  ];

  umbriel.enable = lib.mkDefault true;
  steam.enable = lib.mkDefault true;
  nh.enable = lib.mkDefault true;
  microcode.enable = lib.mkDefault false;
  dns.enable = lib.mkDefault true;
}
