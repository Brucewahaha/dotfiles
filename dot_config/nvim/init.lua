require 'core.options'
require 'core.autocmds'
require 'core.keymaps'
require 'custom.keymaps'
require 'core.lazy'

local local_config = vim.fn.stdpath('config') .. '/local.lua'
if vim.fn.filereadable(local_config) == 1 then
  dofile(local_config)
end
