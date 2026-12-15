return { -- Autocompletion
  'saghen/blink.cmp',
  event = 'VimEnter',
  version = '1.*',
  dependencies = {
    {
      'L3MON4D3/LuaSnip',
      version = '2.*',
      build = (function()
        if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then return end
        return 'make install_jsregexp'
      end)(),
      opts = {},
    },
  },
  opts = {
    keymap = {
      preset = 'default',
      ['<Tab>'] = { 'select_and_accept', 'snippet_forward', 'fallback' },
      ['<A-CR>'] = { 'select_and_accept', 'fallback' },
      ['<S-Tab>'] = { 'fallback' },
      ['<C-n>'] = { 'select_next', 'fallback' },
      ['<C-p>'] = { 'select_prev', 'fallback' },
      ['<C-b>'] = { 'fallback' },
      ['<C-f>'] = { 'fallback' },
      ['<C-e>'] = { 'fallback' },
    },
    appearance = {
      nerd_font_variant = 'mono',
    },
    completion = {
      menu = { auto_show_delay_ms = 200 },
      documentation = { auto_show = false, auto_show_delay_ms = 500 },
      list = {
        selection = {
          preselect = true,
          auto_insert = false,
        },
      },
      accept = {
        auto_brackets = { enabled = false },
      },
    },
    sources = (function()
      local default = { 'lsp', 'path', 'snippets', 'buffer' }
      local providers = {}
      local has_credentials = vim.env.OPENAI_API_KEY and vim.env.OPENAI_API_KEY ~= '' and vim.env.OPENAI_API_URL and vim.env.OPENAI_API_URL ~= ''
      local has_minuet = has_credentials and pcall(require, 'minuet')
      if has_minuet then
        table.insert(default, 'minuet')
        providers.minuet = {
          name = 'minuet',
          module = 'minuet.blink',
          async = true,
          timeout_ms = 2500,
          score_offset = 50,
        }
      end
      return { default = default, providers = providers, min_keyword_length = 2 }
    end)(),
    snippets = { preset = 'luasnip' },
    fuzzy = { implementation = 'lua' },
    signature = { enabled = false },
  },
}
