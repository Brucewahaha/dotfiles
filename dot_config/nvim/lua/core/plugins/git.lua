return {
  'tpope/vim-fugitive',
  cmd = { 'Git', 'G', 'Gdiffsplit', 'Gvdiffsplit' },
  keys = {
    { '<leader>gg', '<cmd>Git<cr>', desc = 'Git status panel' },
    { '<leader>gd', '<cmd>Gvdiffsplit<cr>', desc = 'Git diff against index' },
    { '<leader>gl', '<cmd>Git log --oneline --graph --decorate -100<cr>', desc = 'Git log' },
  },
}
