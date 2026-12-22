vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    if ev.data.spec.name == 'nvim-treesitter' and (ev.data.kind == 'install' or ev.data.kind == 'update') then
      if not ev.data.active then
        vim.cmd.packadd('nvim-treesitter')
      end
      vim.cmd('TSUpdate')
    end
  end,
  desc = 'Run TSUpdate after install/update',
})

vim.pack.add({ { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' } })

local languages = {
  'bash',
  'c',
  'comment',
  'cpp',
  'diff',
  'dockerfile',
  'fish',
  'gitcommit',
  'go',
  'gomod',
  'gosum',
  'gowork',
  'graphql',
  'html',
  'javascript',
  'json',
  'json5',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'python',
  'query',
  'regex',
  'rust',
  'terraform',
  'toml',
  'tsx',
  'typescript',
  'vim',
  'vimdoc',
  'yaml',
}

require('nvim-treesitter').install(languages)

-- Parser names differ from filetypes (bash/sh, tsx/typescriptreact)
local filetypes = vim.iter(languages):map(vim.treesitter.language.get_filetypes):flatten():totable()
table.insert(filetypes, 'yaml.ghaction')

vim.api.nvim_create_autocmd('FileType', {
  pattern = filetypes,
  callback = function()
    -- Parsers install asynchronously, so one may be missing on a fresh machine
    if vim.treesitter.language.add(vim.treesitter.language.get_lang(vim.bo.filetype)) then
      vim.treesitter.start()
    end
  end,
})
