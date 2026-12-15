return {
  { 'NMAC427/guess-indent.nvim', opts = { filetype_exclude = { 'netrw', 'tutor', 'bigfile' } } },
  {
    'mbbill/undotree',
    keys = { { '<leader>u', '<cmd>UndotreeToggle<cr>', desc = 'Undo history' } },
    cmd = 'UndotreeToggle',
    init = function() vim.g.undotree_SetFocusWhenToggle = 1 end,
  },
  {
    'jake-stewart/multicursor.nvim',
    config = function()
      local mc = require 'multicursor-nvim'
      mc.setup()
      local function map(key, action, desc)
        vim.keymap.set({ 'n', 'x' }, '<leader>m' .. key, action, { desc = desc })
      end
      map('n', function() mc.matchAddCursor(1) end, 'Add next match')
      map('p', function() mc.matchAddCursor(-1) end, 'Add previous match')
      map('s', function() mc.matchSkipCursor(1) end, 'Skip match')
      map('a', mc.matchAllAddCursors, 'Add all matches')
      mc.addKeymapLayer(function(set) set('n', '<Esc>', mc.clearCursors) end)
    end,
  },
  { -- Collection of various small independent plugins/modules
    'nvim-mini/mini.nvim',
    config = function()
      require('mini.ai').setup { n_lines = 500 }
      require('mini.comment').setup()
      require('mini.surround').setup()
      local remove = require 'mini.bufremove'
      remove.setup()
      vim.keymap.set('n', '<leader>x', function()
        if vim.bo.buftype ~= '' then return vim.notify 'Use the panel close shortcut here' end
        if #vim.fn.win_findbuf(vim.api.nvim_get_current_buf()) > 1 then
          remove.unshow_in_window()
        else
          remove.delete()
        end
      end, { desc = 'Close buffer, keep split' })
      local statusline = require 'mini.statusline'
      statusline.setup { use_icons = vim.g.have_nerd_font }
      statusline.section_location = function() return '%2l:%-2v' end
    end,
  },
}
