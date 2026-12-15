return {
  { -- Useful plugin to show you pending keybinds.
    'folke/which-key.nvim',
    event = 'VimEnter',
    opts = {
      delay = 0,
      icons = { mappings = vim.g.have_nerd_font },
      spec = {
        { '<leader>m', group = 'Multi-edit', mode = { 'n', 'x' } },
        { '<leader>g', group = 'Git' },
        { '<leader>s', group = '[S]earch', mode = { 'n', 'v' } },
        { '<leader>a', group = '[A]I' },
        { '<leader>o', group = '[O]penCode', mode = { 'n', 'v' } },
        { '<leader>t', group = '[T]oggle' },
        { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } }, -- Enable gitsigns recommended keymaps first
        { 'gr', group = 'LSP Actions', mode = { 'n' } },
      },
    },
  },
  { -- You can easily change to a different colorscheme.
    'folke/tokyonight.nvim',
    priority = 1000, -- Make sure to load this before all the other start plugins.
    config = function()
      require('tokyonight').setup {
        styles = {
          comments = { italic = false }, -- Disable italics in comments
        },
        on_highlights = function(hl, colors)
          hl.IblIndent = { fg = colors.bg_highlight, nocombine = true }
          hl.IblScope = { fg = colors.blue, nocombine = true }
        end,
      }
      vim.cmd.colorscheme 'tokyonight-storm'
    end,
  },
  {
    'folke/todo-comments.nvim',
    event = 'VimEnter',
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = { signs = false },
  },
}
