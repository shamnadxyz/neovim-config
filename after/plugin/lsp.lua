vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
  callback = function(event)
    vim.keymap.set('n', 'grn', vim.lsp.buf.rename, { buffer = event.buf, desc = 'Rename' })
    vim.keymap.set({ 'n', 'x' }, 'gra', vim.lsp.buf.code_action, { buffer = event.buf, desc = 'Code actions' })
    vim.keymap.set('n', 'grr', vim.lsp.buf.references, { buffer = event.buf, desc = 'References' })
    vim.keymap.set('n', 'gri', vim.lsp.buf.implementation, { buffer = event.buf, desc = 'Implementations' })
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { buffer = event.buf, desc = 'Definitions' })
    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, { buffer = event.buf, desc = 'Declarations' })
    vim.keymap.set('n', 'gO', vim.lsp.buf.document_symbol, { buffer = event.buf, desc = 'Document symbols' })
    vim.keymap.set('n', 'gW', vim.lsp.buf.workspace_symbol, { buffer = event.buf, desc = 'Workspace symbols' })
    vim.keymap.set('n', 'grt', vim.lsp.buf.type_definition, { buffer = event.buf, desc = 'Type definitions' })

    local client = vim.lsp.get_client_by_id(event.data.client_id)

    if client and client:supports_method 'textDocument/inlayHint' then
      vim.keymap.set(
        'n',
        '<leader>th',
        function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf }) end,
        { buffer = event.buf, desc = 'Toggle inlay hints' }
      )
    end
  end,
})

local servers = {
  bashls = {},
  biome = {},
  -- cssls = {},
  -- harper_ls = {},
  clangd = {},
  -- html = {},
  -- jsonls = {},
  markdown_oxide = {},
  -- nixd = {},
  -- postgres_lsp = {},
  -- prismals = {},
  taplo = {},
  -- tinymist = {},
  ruff = {},
  ty = {},
  rust_analyzer = {},
  -- svelte = {},
  -- tailwindcss = {},
  ts_ls = {},
  lua_ls = {
    on_init = function(client)
      client.server_capabilities.documentFormattingProvider = false

      if client.workspace_folders then
        local path = client.workspace_folders[1].name
        if
          path ~= vim.fn.stdpath 'config'
          and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc'))
        then
          return
        end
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
      Lua = {
        format = { enable = false },
      },
    },
  },
}

for name, config in pairs(servers) do
  config.capabilities = require('blink.cmp').get_lsp_capabilities(config.capabilities)
  vim.lsp.config(name, config)
  vim.lsp.enable(name)
end

local virt_text_opts = {
  spacing = 4,
  source = 'if_many',
  virt_text_pos = 'eol_right_align',
}

local show_virt_text = false

--- @param diagnostic? vim.Diagnostic
--- @param bufnr integer
local function on_jump(diagnostic, bufnr)
  if not diagnostic then return end

  vim.diagnostic.show(
    diagnostic.namespace,
    bufnr,
    { diagnostic },
    { virtual_lines = { current_line = true }, virtual_text = false }
  )
end

vim.diagnostic.config {
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = vim.diagnostic.severity.ERROR },
  update_in_insert = false,
  virtual_text = show_virt_text,
  jump = { on_jump = on_jump },
}

vim.keymap.set('n', '<leader>tv', function()
  show_virt_text = not show_virt_text
  vim.diagnostic.config {
    virtual_text = show_virt_text and virt_text_opts or false,
  }
end, { desc = 'Toggle Virtual Text' })
