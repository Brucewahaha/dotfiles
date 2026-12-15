-- Detect before language plugins start; never change the file's contents.
vim.filetype.add {
  pattern = {
    ['.*'] = {
      function(_, buf)
        if not buf or not vim.api.nvim_buf_is_loaded(buf) or vim.bo[buf].buftype ~= '' then return end
        local count = vim.api.nvim_buf_line_count(buf)
        local size = vim.api.nvim_buf_get_offset(buf, count)
        if size >= 2 * 1024 * 1024 or count >= 50000 then return 'bigfile' end
        if size > 20000 then
          for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
            if #line > 20000 then return 'bigfile' end
          end
        end
      end,
      { priority = 1000 },
    },
  },
}

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'bigfile',
  callback = function(event)
    vim.b[event.buf].completion = false
    vim.diagnostic.enable(false, { bufnr = event.buf })
    vim.notify 'Large file: reduced highlighting, completion and language tools'
  end,
})

vim.api.nvim_create_autocmd('BufReadPost', {
  desc = 'Restore the last editing position in regular files',
  callback = function(event)
    local buf = event.buf
    if vim.bo[buf].buftype ~= '' or vim.tbl_contains({ 'gitcommit', 'gitrebase' }, vim.bo[buf].filetype) then return end
    local pos = vim.api.nvim_buf_get_mark(buf, '"')
    if pos[1] > 0 and pos[1] <= vim.api.nvim_buf_line_count(buf) and vim.api.nvim_get_current_buf() == buf then
      vim.api.nvim_win_set_cursor(0, pos)
    end
  end,
})

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('core-highlight-yank', { clear = true }),
  callback = function() vim.hl.on_yank() end,
})
