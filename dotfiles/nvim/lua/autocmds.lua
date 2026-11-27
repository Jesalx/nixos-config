-- Toggle relative line numbers based on mode and focus
local line_numbers_group = vim.api.nvim_create_augroup('jesal/toggle-line-numbers', {})
vim.api.nvim_create_autocmd({ 'BufEnter', 'FocusGained', 'CmdlineLeave', 'WinEnter' }, {
  group = line_numbers_group,
  desc = 'Toggle relative line numbers on',
  callback = function()
    if vim.wo.nu and not vim.startswith(vim.api.nvim_get_mode().mode, 'i') then
      vim.wo.relativenumber = true
    end
  end,
})
vim.api.nvim_create_autocmd({ 'BufLeave', 'FocusLost', 'CmdlineEnter', 'WinLeave' }, {
  group = line_numbers_group,
  desc = 'Toggle relative line numbers off',
  callback = function(args)
    if vim.wo.nu then
      vim.wo.relativenumber = false
    end

    -- Redraw here to avoid having to first write something for the line numbers to update.
    if args.event == 'CmdlineEnter' then
      if not vim.tbl_contains({ '@', '-' }, vim.v.event.cmdtype) then
        vim.cmd.redraw()
      end
    end
  end,
})

-- Auto-reload files changed outside of Neovim
vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'CursorHold', 'CursorHoldI' }, {
  group = vim.api.nvim_create_augroup('jesal/checktime', {}),
  desc = 'Reload files changed outside of Neovim',
  callback = function()
    if vim.fn.getcmdwintype() == '' then
      vim.cmd.checktime()
    end
  end,
})

-- Highlight when yanking (copying) text
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('jesal/highlight-yank', {}),
  callback = function()
    vim.hl.hl_op()
  end,
})

-- Enable spell checking for prose filetypes
local spell_compiled = false
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('jesal/spell', {}),
  desc = 'Enable spell checking for prose filetypes',
  pattern = { 'gitcommit', 'markdown', 'plaintex', 'tex', 'text' },
  callback = function()
    local spellfile = vim.fn.stdpath('config') .. '/spell/en.utf-8.add'
    vim.opt_local.spell = true
    vim.opt_local.spellfile = spellfile

    -- Recompile the custom word list when the .add file is newer than the .spl
    if not spell_compiled then
      spell_compiled = true
      local add_stat = vim.uv.fs_stat(spellfile)
      local spl_stat = vim.uv.fs_stat(spellfile .. '.spl')
      if add_stat and (not spl_stat or add_stat.mtime.sec > spl_stat.mtime.sec) then
        vim.cmd.mkspell({ spellfile, bang = true, mods = { silent = true } })
      end
    end
  end,
})

-- Disable expensive features for large files
vim.api.nvim_create_autocmd('BufReadPre', {
  group = vim.api.nvim_create_augroup('jesal/bigfile', {}),
  desc = 'Disable expensive features for large files',
  callback = function(args)
    local size = vim.fn.getfsize(args.match)
    if size <= 0 or size < 1024 * 1024 then
      return
    end

    vim.b[args.buf].bigfile = true
    vim.opt_local.swapfile = false
    vim.opt_local.foldmethod = 'manual'
    vim.opt_local.undolevels = -1
    vim.opt_local.undoreload = 0
    vim.opt_local.list = false

    vim.schedule(function()
      vim.bo[args.buf].syntax = ''
      vim.treesitter.stop(args.buf)
    end)
  end,
})

-- Create missing parent directories on write, like `:write ++p`
vim.api.nvim_create_autocmd({ 'BufWritePre', 'FileWritePre' }, {
  group = vim.api.nvim_create_augroup('jesal/auto-mkdir', {}),
  desc = 'Create missing parent directories on write',
  callback = function(args)
    -- Skip URIs (scp://, oil://, ...), where a local mkdir is wrong
    if not args.match:match('://') then
      vim.fn.mkdir(vim.fn.fnamemodify(args.match, ':p:h'), 'p')
    end
  end,
})

-- Make new scripts executable on write. Existing files keep their permissions,
-- so a shebang file kept non-executable on purpose is never flipped.
local chmod_group = vim.api.nvim_create_augroup('jesal/chmod-x', {})
local new_files = {} ---@type table<integer, true>
vim.api.nvim_create_autocmd('BufWritePre', {
  group = chmod_group,
  desc = 'Remember whether the file is new',
  callback = function(args)
    if not args.match:match('://') and not vim.uv.fs_stat(args.match) then
      new_files[args.buf] = true
    end
  end,
})
vim.api.nvim_create_autocmd('BufWritePost', {
  group = chmod_group,
  desc = 'Make new files with a shebang executable',
  callback = function(args)
    local is_new = new_files[args.buf]
    new_files[args.buf] = nil
    if not is_new or not vim.startswith(vim.api.nvim_buf_get_lines(args.buf, 0, 1, false)[1], '#!') then
      return
    end
    vim.fn.setfperm(args.match, (vim.fn.getfperm(args.match):gsub('(r.)-', '%1x')))
  end,
})

-- Open `file:line` (as printed by compilers, rg, stack traces) at that line
vim.api.nvim_create_autocmd('BufNewFile', {
  group = vim.api.nvim_create_augroup('jesal/file-line', {}),
  desc = 'Open file:line at the given line',
  callback = function(args)
    local file, line, col = args.match:match('^(.-):(%d+):?(%d*)$')
    if not file or vim.fn.filereadable(file) == 0 then
      return
    end
    -- Deferred so the placeholder buffer finishes loading before it is replaced
    vim.schedule(function()
      vim.cmd.edit(vim.fn.fnameescape(file))
      local last = vim.api.nvim_buf_line_count(0)
      vim.api.nvim_win_set_cursor(0, { math.min(tonumber(line), last), math.max(0, (tonumber(col) or 1) - 1) })
      if vim.api.nvim_buf_is_valid(args.buf) then
        vim.api.nvim_buf_delete(args.buf, { force = true })
      end
    end)
  end,
})

-- Detect filetype for stdin buffers (e.g. curl ... | nvim)
vim.api.nvim_create_autocmd('StdinReadPost', {
  group = vim.api.nvim_create_augroup('jesal/stdin-filetype', {}),
  desc = 'Detect filetype from content when reading from stdin',
  callback = function(args)
    vim.bo[args.buf].modified = false
    if vim.bo[args.buf].filetype ~= '' then
      return
    end
    local line_count = vim.api.nvim_buf_line_count(args.buf)
    if vim.api.nvim_buf_get_offset(args.buf, line_count) > 1024 * 1024 then
      return
    end
    local lines = vim.api.nvim_buf_get_lines(args.buf, 0, -1, false)
    local first_char
    for _, line in ipairs(lines) do
      first_char = line:match('%S')
      if first_char then
        break
      end
    end
    if first_char ~= '{' and first_char ~= '[' then
      return
    end
    local ok = pcall(vim.json.decode, table.concat(lines, '\n'))
    if ok then
      vim.bo[args.buf].filetype = 'json'
    end
  end,
})

-- Close certain filetypes with 'q'
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('jesal/close-with-q', {}),
  desc = 'Close with <q>',
  pattern = {
    'git',
    'godoc',
    'help',
    'man',
    'nvim-pack',
    'qf',
    'scratch',
  },
  callback = function(args)
    if args.match ~= 'help' or not vim.bo[args.buf].modifiable then
      vim.keymap.set('n', 'q', '<cmd>quit<cr>', { buffer = args.buf })
    end
  end,
})
