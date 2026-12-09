vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
  callback = function(event)
    local fzf = require("fzf-lua")

    vim.lsp.document_color.enable(true, nil, { style = "virtual" })

    vim.keymap.set("n", "grn", vim.lsp.buf.rename, { buffer = event.buf, desc = "Rename" })

    vim.keymap.set(
      { "n", "x" },
      "gra",
      fzf.lsp_code_actions,
      { buffer = event.buf, desc = "Goto Code Action" }
    )

    vim.keymap.set("n", "grr", fzf.lsp_references, { buffer = event.buf, desc = "Goto References" })

    vim.keymap.set(
      "n",
      "gri",
      fzf.lsp_implementations,
      { buffer = event.buf, desc = "Goto Implementation" }
    )

    vim.keymap.set("n", "gd", fzf.lsp_definitions, { buffer = event.buf, desc = "Goto Definition" })

    vim.keymap.set(
      "n",
      "gD",
      fzf.lsp_declarations,
      { buffer = event.buf, desc = "Goto Declaration" }
    )

    vim.keymap.set(
      "n",
      "gO",
      fzf.lsp_document_symbols,
      { buffer = event.buf, desc = "Open Document Symbols" }
    )

    vim.keymap.set(
      "n",
      "gW",
      fzf.lsp_workspace_symbols,
      { buffer = event.buf, desc = "Open Workspace Symbols" }
    )

    vim.keymap.set(
      "n",
      "grt",
      fzf.lsp_typedefs,
      { buffer = event.buf, desc = "Goto Type Definition" }
    )

    local client = vim.lsp.get_client_by_id(event.data.client_id)

    if client and client:supports_method("textDocument/inlayHint") then
      vim.keymap.set("n", "<leader>th", function()
        vim.lsp.inlay_hint.enable(
          not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }),
          { bufnr = event.buf }
        )
      end, { buffer = event.buf, desc = "Toggle Inlay Hints" })
    end
  end,
})

-- LSP servers to be configured
-- Uncomment the specific servers below to enable them
local servers = {
  bashls = {},
  biome = {},
  clangd = {},
  cssls = {},
  harper_ls = {},
  html = {},
  jsonls = {},
  markdown_oxide = {},
  postgres_lsp = {},
  pyright = {},
  ruff = {},
  rust_analyzer = {},
  svelte = {},
  tailwindcss = {},
  ts_ls = {},
  lua_ls = {
    settings = {
      Lua = {
        diagnostics = { globals = { "vim" } },
        runtime = { version = "LuaJIT", path = vim.split(package.path, ";") },
        workspace = {
          -- Don't analyze code from submodules
          ignoreSubmodules = true,
          -- Add Neovim's methods for easier code writing
          library = { vim.env.VIMRUNTIME },
          completion = {
            callSnippet = "Replace",
          },
        },
      },
    },
  },
}

for name, config in pairs(servers) do
  config.capabilities = require("blink.cmp").get_lsp_capabilities(config.capabilities)
  vim.lsp.config(name, config)
  vim.lsp.enable(name)
end

local severity_icons = {
  [vim.diagnostic.severity.ERROR] = "󰅚 ",
  [vim.diagnostic.severity.WARN] = "󰀪 ",
  [vim.diagnostic.severity.INFO] = "󰋽 ",
  [vim.diagnostic.severity.HINT] = "󰌶 ",
}

local virt_text_opts = {
  spacing = 2,
  source = "if_many",
  virt_text_pos = "eol_right_align",
  prefix = function(diagnostic)
    return severity_icons[diagnostic.severity] or "●"
  end,
}

local show_virt_text = false

--- @param diagnostic? vim.Diagnostic
--- @param bufnr integer
local function on_jump(diagnostic, bufnr)
  if not diagnostic then
    return
  end

  vim.diagnostic.show(
    diagnostic.namespace,
    bufnr,
    { diagnostic },
    { virtual_lines = { current_line = true }, virtual_text = false }
  )
end

vim.diagnostic.config({
  severity_sort = true,
  float = { border = "rounded", source = "if_many" },
  underline = { severity = vim.diagnostic.severity.ERROR },
  signs = {
    text = severity_icons,
  },
  update_in_insert = false,
  virtual_text = show_virt_text,
  jump = { on_jump = on_jump },
})

-- Toggle virtual text
vim.keymap.set("n", "<leader>tv", function()
  show_virt_text = not show_virt_text
  vim.diagnostic.config({
    virtual_text = show_virt_text and virt_text_opts or false,
  })
end, { desc = "Toggle Virtual Text" })
