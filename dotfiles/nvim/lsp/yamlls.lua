---@type vim.lsp.Config
return {
  cmd = { 'yaml-language-server', '--stdio' },
  filetypes = { 'yaml', 'yaml.docker-compose', 'yaml.ghaction', 'yaml.gitlab' },
  root_markers = { '.git' },
}
