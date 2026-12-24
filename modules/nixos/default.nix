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
    ./onepassword.nix
  ];

  umbriel.enable = lib.mkDefault true;
  steam.enable = lib.mkDefault true;
  nh.enable = lib.mkDefault true;
  dns.enable = lib.mkDefault true;
  onepassword.enable = lib.mkDefault true;
}
