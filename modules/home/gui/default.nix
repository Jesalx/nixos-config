{lib, ...}: {
  imports = [
    ./umbriel.nix
    ./theme.nix
    ./firefox.nix
    ./steam-vpn-exclude.nix
    ./zotero.nix
    ./claude-desktop.nix
  ];

  umbriel.enable = lib.mkDefault true;
  theme.enable = lib.mkDefault true;
  firefox.enable = lib.mkDefault true;
  steam-vpn-exclude.enable = lib.mkDefault true;
  zotero.enable = lib.mkDefault true;
  claude-desktop.enable = lib.mkDefault true;
}
