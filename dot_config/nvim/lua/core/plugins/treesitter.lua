return { -- Highlight, edit, and navigate code
  'nvim-treesitter/nvim-treesitter',
  lazy = false,
  build = ':TSUpdate',
  branch = 'main',
  config = function()
    local parsers = { 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc' }
    require('nvim-treesitter').install(parsers)
    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('core-treesitter-start', { clear = true }),
      callback = function(event)
        if event.match ~= 'bigfile' then pcall(vim.treesitter.start, event.buf) end
      end,
    })
  end,
}
