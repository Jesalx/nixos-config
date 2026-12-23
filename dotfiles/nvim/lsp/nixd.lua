-- This directory is linked from <flake>/dotfiles/nvim. The git+file scheme keeps
-- getFlake from copying ignored files and VCS history into the Nix store.
local root = vim.fs.dirname(vim.fs.dirname(vim.uv.fs_realpath(vim.fn.stdpath('config'))))
local options = ('(builtins.getFlake "git+file://%s").nixosConfigurations.default.options'):format(root)

---@type vim.lsp.Config
return {
  cmd = { 'nixd' },
  filetypes = { 'nix' },
  root_markers = { 'flake.nix', '.git' },
  settings = {
    nixd = {
      options = {
        nixos = { expr = options },
        home_manager = { expr = options .. '.home-manager.users.type.getSubOptions []' },
      },
    },
  },
}
