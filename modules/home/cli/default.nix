{lib, ...}: {
  imports = [
    ./agents.nix
    ./antigravity.nix
    ./atuin.nix
    ./claude.nix
    ./development.nix
    ./go.nix
    ./keyboards.nix
    ./rust.nix
    ./ghostty.nix
    ./direnv.nix
    ./git.nix
    ./herdr.nix
    ./jujutsu.nix
    ./llama-cpp.nix
    ./neovim.nix
    ./starship.nix
    ./zsh.nix
  ];

  agents.enable = lib.mkDefault true;
  antigravity.enable = lib.mkDefault true;
  atuin.enable = lib.mkDefault true;
  claude.enable = lib.mkDefault true;
  development.enable = lib.mkDefault true;
  go.enable = lib.mkDefault true;
  keyboards.enable = lib.mkDefault true;
  rust.enable = lib.mkDefault true;
  git.enable = lib.mkDefault true;
  herdr.enable = lib.mkDefault true;
  jujutsu.enable = lib.mkDefault true;
  ghostty.enable = lib.mkDefault true;
  llama-cpp.enable = lib.mkDefault true;
  direnv.enable = lib.mkDefault true;
  lazygit.enable = lib.mkDefault true;
  neovim.enable = lib.mkDefault true;
  zsh.enable = lib.mkDefault true;
  starship.enable = lib.mkDefault true;
}
