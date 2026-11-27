local t = require('helpers')

--- Create a scratch buffer, set its content, and fire StdinReadPost.
--- @param lines string[]
--- @return integer buf
local function stdin_buf(lines)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_exec_autocmds('StdinReadPost', { buffer = buf })
  return buf
end

t.describe('autocmds', function()
  t.describe('stdin filetype detection', function()
    t.it('detects JSON object', function()
      local buf = stdin_buf({ '{"key": "value"}' })
      t.eq(vim.bo[buf].filetype, 'json')
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    t.it('detects JSON array', function()
      local buf = stdin_buf({ '[{"id": 1}, {"id": 2}]' })
      t.eq(vim.bo[buf].filetype, 'json')
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    t.it('does not set filetype for non-JSON content', function()
      local buf = stdin_buf({ 'hello world' })
      t.eq(vim.bo[buf].filetype, '')
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    t.it('skips detection when filetype is already set', function()
      local buf = vim.api.nvim_create_buf(false, true)
      vim.bo[buf].filetype = 'markdown'
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { '{"key": "value"}' })
      vim.api.nvim_exec_autocmds('StdinReadPost', { buffer = buf })
      t.eq(vim.bo[buf].filetype, 'markdown')
      vim.api.nvim_buf_delete(buf, { force = true })
    end)

    t.it('clears modified flag', function()
      local buf = stdin_buf({ 'plain text' })
      t.eq(vim.bo[buf].modified, false)
      vim.api.nvim_buf_delete(buf, { force = true })
    end)
  end)

  t.describe('auto mkdir on write', function()
    t.it('creates missing parent directories', function()
      local root = vim.fn.tempname()
      local path = root .. '/a/b/file.txt'
      vim.cmd.edit(path)
      vim.cmd.write()
      t.eq(vim.fn.filereadable(path), 1)
      vim.cmd.bwipeout()
      vim.fn.delete(root, 'rf')
    end)
  end)

  t.describe('chmod +x on write', function()
    --- Edit `path`, replace its content with `lines`, write it, and return its permissions.
    --- @param path string
    --- @param lines string[]
    --- @return string
    local function write_perm(path, lines)
      vim.cmd.edit(path)
      vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
      vim.cmd.write()
      vim.cmd.bwipeout()
      local perm = vim.fn.getfperm(path)
      vim.fn.delete(path)
      return perm
    end

    t.it('makes a new file with a shebang executable', function()
      local perm = write_perm(vim.fn.tempname(), { '#!/bin/sh', 'echo hi' })
      t.eq(perm:sub(3, 3), 'x')
    end)

    t.it('leaves a new file without a shebang non-executable', function()
      local perm = write_perm(vim.fn.tempname(), { 'echo hi' })
      t.eq(perm:sub(3, 3), '-')
    end)

    t.it('leaves an existing non-executable file unchanged', function()
      local path = vim.fn.tempname()
      vim.fn.writefile({ '#!/bin/sh' }, path)
      vim.fn.setfperm(path, 'rw-r--r--')
      local perm = write_perm(path, { '#!/bin/sh', 'echo hi' })
      t.eq(perm, 'rw-r--r--')
    end)
  end)
end)
