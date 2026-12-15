return {
  'neovim/nvim-lspconfig',
  dependencies = {
    {
      'mason-org/mason.nvim',
      opts = {},
    },
    'mason-org/mason-lspconfig.nvim',
    { 'j-hui/fidget.nvim', opts = {} },
  },
  config = function()
    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('core-lsp-attach', { clear = true }),
      callback = function(event)
        local map = function(keys, func, desc, mode)
          mode = mode or 'n'
          vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
        end
        local builtin = require 'telescope.builtin'
        map('gd', builtin.lsp_definitions, 'Go to definition')
        map('gD', function() builtin.lsp_definitions { jump_type = 'vsplit' } end, 'Definition in split')
        map('gr', builtin.lsp_references, 'Find references')
        map('gh', vim.lsp.buf.hover, 'Hover documentation')
        map('<A-,>', '<C-o>', 'Jump back')
        map('grr', builtin.lsp_references, 'References')
        map('gri', builtin.lsp_implementations, 'Implementation')
        map('grd', builtin.lsp_definitions, 'Definition')
        map('gO', builtin.lsp_document_symbols, 'Document symbols')
        map('gW', builtin.lsp_dynamic_workspace_symbols, 'Workspace symbols')
        map('grt', builtin.lsp_type_definitions, 'Type definition')
        map('grn', vim.lsp.buf.rename, '[R]e[n]ame')
        map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })
        map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client:supports_method('textDocument/documentHighlight', event.buf) then
          local highlight_augroup = vim.api.nvim_create_augroup('core-lsp-highlight', { clear = false })
          vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
            buffer = event.buf,
            group = highlight_augroup,
            callback = vim.lsp.buf.document_highlight,
          })
          vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
            buffer = event.buf,
            group = highlight_augroup,
            callback = vim.lsp.buf.clear_references,
          })
          vim.api.nvim_create_autocmd('LspDetach', {
            group = vim.api.nvim_create_augroup('core-lsp-detach', { clear = true }),
            callback = function(event2)
              vim.lsp.buf.clear_references()
              vim.api.nvim_clear_autocmds { group = 'core-lsp-highlight', buffer = event2.buf }
            end,
          })
        end
        if client and client:supports_method('textDocument/inlayHint', event.buf) then
          map('<leader>th', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end, '[T]oggle Inlay [H]ints')
        end
      end,
    })
    local servers = {
      bashls = {},
      clangd = {},
      clojure_lsp = {},
      gopls = {},
      hls = {},
      html = {},
      jdtls = {},
      jsonls = {},
      kotlin_language_server = {},
      lemminx = {},
      omnisharp = {},
      pyright = {},
      rust_analyzer = {},
      ts_ls = {},
      lua_ls = {
        on_init = function(client)
          if client.workspace_folders then
            local path = client.workspace_folders[1].name
            if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
          end
          client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
            runtime = {
              version = 'LuaJIT',
              path = { 'lua/?.lua', 'lua/?/init.lua' },
            },
            workspace = {
              checkThirdParty = false,
              library = vim.tbl_extend('force', vim.api.nvim_get_runtime_file('', true), {
                '${3rd}/luv/library',
                '${3rd}/busted/library',
              }),
            },
          })
        end,
        settings = {
          Lua = {},
        },
      },
    }
    if vim.fn.executable 'sourcekit-lsp' == 1 then servers.sourcekit = {} end
    local server_commands = {
      bashls = { 'bash-language-server' },
      clangd = { 'clangd' },
      clojure_lsp = { 'clojure-lsp' },
      gopls = { 'gopls', 'go' },
      hls = { 'haskell-language-server-wrapper' },
      html = { 'vscode-html-language-server' },
      jdtls = { 'jdtls', 'java' },
      jsonls = { 'vscode-json-language-server' },
      kotlin_language_server = { 'kotlin-language-server' },
      lemminx = { 'lemminx' },
      lua_ls = { 'lua-language-server' },
      omnisharp = { 'omnisharp', 'dotnet' },
      pyright = { 'pyright-langserver' },
      rust_analyzer = { 'rust-analyzer', 'cargo' },
      sourcekit = { 'sourcekit-lsp' },
      ts_ls = { 'typescript-language-server' },
    }
    local function server_available(name)
      for _, command in ipairs(server_commands[name] or {}) do
        if vim.fn.executable(command) ~= 1 then return false end
      end
      return true
    end
    for name, server in pairs(servers) do
      if server_available(name) then
        vim.lsp.config(name, server)
        vim.lsp.enable(name)
      end
    end
    local language_requirements = {
      bash = { server = 'bashls', packages = 'bash-language-server' },
      c = { server = 'clangd', packages = 'clangd clang-format' },
      cpp = { server = 'clangd', packages = 'clangd clang-format' },
      clojure = { server = 'clojure_lsp', packages = 'clojure-lsp clj-kondo cljfmt' },
      go = { server = 'gopls', packages = 'gopls gofumpt golangci-lint', runtime = 'Go is also required' },
      haskell = { server = 'hls', packages = 'haskell-language-server fourmolu hlint' },
      html = { server = 'html', packages = 'html-lsp prettier', runtime = 'Node.js is also required' },
      java = { server = 'jdtls', packages = 'jdtls google-java-format checkstyle', runtime = 'a JDK is also required' },
      javascript = { server = 'ts_ls', packages = 'typescript-language-server prettier eslint_d', runtime = 'Node.js is also required' },
      javascriptreact = { server = 'ts_ls', packages = 'typescript-language-server prettier eslint_d', runtime = 'Node.js is also required' },
      json = { server = 'jsonls', packages = 'json-lsp prettier jsonlint', runtime = 'Node.js is also required' },
      jsonc = { server = 'jsonls', packages = 'json-lsp prettier jsonlint', runtime = 'Node.js is also required' },
      kotlin = { server = 'kotlin_language_server', packages = 'kotlin-language-server ktlint' },
      lua = { server = 'lua_ls', packages = 'lua-language-server stylua' },
      python = { server = 'pyright', packages = 'pyright ruff' },
      rust = { server = 'rust_analyzer', packages = 'rust-analyzer', runtime = 'Rust toolchain is also required for rustfmt and clippy' },
      sh = { server = 'bashls', packages = 'bash-language-server shfmt shellcheck' },
      swift = { server = 'sourcekit', packages = 'swiftformat swiftlint', runtime = 'Swift toolchain is also required' },
      typescript = { server = 'ts_ls', packages = 'typescript-language-server prettier eslint_d', runtime = 'Node.js is also required' },
      typescriptreact = { server = 'ts_ls', packages = 'typescript-language-server prettier eslint_d', runtime = 'Node.js is also required' },
      xml = { server = 'lemminx', packages = 'lemminx xmlformatter' },
    }
    local notified = {}
    vim.api.nvim_create_autocmd('FileType', {
      pattern = vim.tbl_keys(language_requirements),
      callback = function(event)
        local filetype = vim.bo[event.buf].filetype
        local requirement = language_requirements[filetype]
        if requirement and not server_available(requirement.server) and not notified[filetype] then
          notified[filetype] = true
          local message = ('LSP for %s is unavailable. Run :MasonInstall %s'):format(filetype, requirement.packages)
          if requirement.runtime then message = message .. '. ' .. requirement.runtime .. '.' end
          vim.notify(message, vim.log.levels.WARN, { title = 'Neovim language tools' })
        end
      end,
    })
  end,
}
