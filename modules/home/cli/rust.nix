{
  pkgs,
  lib,
  config,
  ...
}: {
  options = {
    rust.enable = lib.mkEnableOption "enables Rust development tools";
  };
  config = lib.mkIf config.rust.enable {
    home.packages = with pkgs; [
      rustc
      cargo
      rust-analyzer
      rustfmt
      clippy
      lld
    ];
    # Neovim runs Mason's rust-analyzer, which lacks the nixpkgs wrapper that sets this.
    home.sessionVariables.RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
  };
}
