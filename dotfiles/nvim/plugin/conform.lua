-- These run immediately (equivalent to lazy.nvim's `init` function)
vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
vim.g.autoformat = true

vim.keymap.set('n', '<leader>tf', function()
  vim.g.autoformat = not vim.g.autoformat
  vim.notify(string.format('Format on save %s', vim.g.autoformat and 'enabled' or 'disabled'), vim.log.levels.INFO)
end, { desc = '[T]oggle [F]ormat on Save' })

vim.api.nvim_create_autocmd({ 'BufReadPre', 'BufNewFile' }, {
  once = true,
  callback = function()
    vim.pack.add({ 'https://github.com/stevearc/conform.nvim' })

    require('conform').setup({
      notify_on_error = false,
      default_format_opts = {
        timeout_ms = 750,
        lsp_format = 'fallback',
      },
      format_on_save = function(_)
        if not vim.g.autoformat then
          return nil
        end
        return {}
      end,

      formatters = {
        gofumpt = {
          prepend_args = { '-extra' },
        },
        dprint = {
          prepend_args = { '--config', vim.fn.stdpath('config') .. '/dprint.jsonc' },
        },
      },
      formatters_by_ft = {
        c = { lsp_format = 'prefer' },
        lua = { 'stylua' },
        nix = { 'alejandra' },
        go = { 'goimports', 'gofumpt' },
        python = { 'ruff_fix', 'ruff_format' },
        javascript = { 'biome', 'dprint', stop_after_first = true },
        typescript = { 'biome', 'dprint', stop_after_first = true },
        yaml = { 'yamlfmt' },
        json = { 'dprint' },
        jsonc = { 'dprint' },
        toml = { 'dprint' },
        markdown = { 'dprint' },
        sh = { 'shfmt' },
        rust = { 'rustfmt', lsp_format = 'prefer' },
        terraform = { 'terraform_fmt' },
        ['terraform-vars'] = { 'terraform_fmt' },
        ['_'] = { 'trim_whitespace', 'trim_newlines' },
      },
    })
  end,
})

vim.keymap.set('', '<leader>f', function()
  require('conform').format({ async = true })
end, { desc = '[F]ormat buffer' })
