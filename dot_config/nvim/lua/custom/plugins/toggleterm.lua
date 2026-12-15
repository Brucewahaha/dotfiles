local editor

local function focus_terminal()
  local term = require('toggleterm.terminal').get(1)
  if term and term:is_focused() then
    if editor and vim.api.nvim_win_is_valid(editor) and vim.api.nvim_win_get_tabpage(editor) == vim.api.nvim_get_current_tabpage() then
      vim.api.nvim_set_current_win(editor)
    else
      vim.cmd 'wincmd p'
    end
    return
  end
  editor = vim.api.nvim_get_current_win()
  if term and term:is_open() then
    term:focus()
    vim.cmd.startinsert()
  else
    vim.cmd '1ToggleTerm'
  end
end

return {
  'akinsho/toggleterm.nvim',
  version = '*',
  opts = { direction = 'horizontal', size = 15, shade_terminals = true },
  keys = {
    { '<C-`>', focus_terminal, mode = { 'n', 't' }, desc = 'Focus terminal or editor' },
    { '<leader>tf', focus_terminal, desc = 'Focus terminal or editor' },
    { '<leader>tt', '<cmd>1ToggleTerm<cr>', mode = { 'n', 't' }, desc = 'Show or hide terminal' },
  },
}
