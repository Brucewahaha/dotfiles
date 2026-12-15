local function select_window()
  local win = require('window-picker').pick_window()
  if win and vim.api.nvim_win_is_valid(win) then vim.api.nvim_set_current_win(win) end
end

return {
  's1n7ax/nvim-window-picker',
  main = 'window-picker',
  opts = { hint = 'floating-big-letter' },
  keys = {
    { '<A-o>', select_window, desc = 'Select window' },
    { '<leader>w', select_window, desc = 'Select window' },
  },
}
