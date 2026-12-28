vim.api.nvim_create_autocmd({ 'BufReadPre', 'BufNewFile' }, {
  once = true,
  callback = function()
    vim.pack.add({ 'https://github.com/mfussenegger/nvim-lint' })

    local lint = require('lint')

    -- Run selene from the nearest ancestor containing selene.toml,
    -- so it picks up our config even for files in subdirectories.
    local selene = lint.linters.selene
    selene.cwd = vim.fn.fnamemodify(vim.fn.findfile('selene.toml', '.;'), ':p:h')
    lint.linters.selene = selene

    lint.linters.yamllint.args = {
      '-d',
      '{extends: default, rules: {document-start: disable, line-length: {max: 100}}}',
      '-f',
      'parsable',
      '-',
    }

    lint.linters.markdownlint.args = {
      '--stdin',
      '--disable',
      'MD013',
    }

    -- nvim-lint's own definition looks for go.mod once, from Neovim's working
    -- directory, so it fails on files that belong to another module.
    lint.linters.golangcilint = function()
      local file = vim.api.nvim_buf_get_name(0)
      local module_root = vim.fs.root(0, 'go.mod')
      return {
        cmd = 'golangci-lint',
        cwd = module_root,
        append_fname = false,
        args = {
          'run',
          '--output.json.path=stdout',
          '--output.text.path=',
          '--show-stats=false',
          '--issues-exit-code=0',
          '--path-mode=abs',
          '--allow-parallel-runners',
          -- A file on its own cannot see the rest of its package
          module_root and vim.fs.dirname(file) or file,
        },
        stream = 'stdout',
        parser = require('lint.linters.golangcilint').parser,
      }
    end

    lint.linters_by_ft = {
      lua = { 'selene' },
      markdown = { 'markdownlint' },
      go = { 'golangcilint' },
      terraform = { 'tflint' },
      yaml = { 'yamllint' },
      ghaction = { 'actionlint' },
    }

    local function lint_buffer()
      local file = vim.api.nvim_buf_get_name(0)
      -- Prompts opened from Claude Code are markdown files, but not documents
      local is_claude_prompt = vim.fs.basename(file):find('^claude%-prompt%-')
      -- Only run the linter in buffers that you can modify
      if vim.bo.modifiable and not vim.bo.readonly and not is_claude_prompt then
        -- Linters that do not read stdin would miss unsaved edits, or fail on a file not yet written
        local is_saved = not vim.bo.modified and vim.fn.filereadable(file) == 1
        lint.try_lint(nil, { filter = not is_saved and 'stdin' or nil })
      end
    end

    -- Create autocommand which carries out the actual linting
    local lint_augroup = vim.api.nvim_create_augroup('jesal/lint', { clear = true })
    vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
      group = lint_augroup,
      callback = lint_buffer,
    })

    -- Trigger lint for the current buffer since we just loaded
    lint_buffer()
  end,
})
