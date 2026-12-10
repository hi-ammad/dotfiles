local api = vim.api
local lsp = vim.lsp
local diagnostic = vim.diagnostic
local severity = diagnostic.severity
local map = vim.keymap.set
local path = require("utils.path")

-- Diagnostics

diagnostic.config({
  virtual_text = {
    spacing = 4,
    prefix = "●",
  },

  signs = {
    text = {
      [severity.ERROR] = "E",
      [severity.WARN] = "W",
      [severity.INFO] = "I",
      [severity.HINT] = "H",
    },
  },

  underline = true,
  update_in_insert = false,
  severity_sort = true,

  float = {
    border = "rounded",
    source = "if_many",
  },
})

-- LSP lifecycle

local group = api.nvim_create_augroup("NativeLsp", {
  clear = true,
})

api.nvim_create_autocmd("LspAttach", {
  group = group,
  desc = "Configure attached language server",

  callback = function(event)
    local buf = event.buf
    local client = lsp.get_client_by_id(event.data.client_id)

    if not client then
      return
    end

    local function bind(mode, lhs, rhs, desc)
      map(mode, lhs, rhs, {
        buf = buf,
        silent = true,
        desc = desc,
      })
    end

    -- Navigation

    bind("n", "gd", lsp.buf.definition, "Go to definition")
    bind("n", "gD", lsp.buf.declaration, "Go to declaration")
    bind("n", "gi", lsp.buf.implementation, "Go to implementation")
    bind("n", "gr", lsp.buf.references, "Find references")
    bind("n", "gy", lsp.buf.type_definition, "Go to type definition")

    -- Documentation

    bind("n", "K", lsp.buf.hover, "Hover documentation")

    bind(
      { "n", "i" },
      "<leader>ls",
      lsp.buf.signature_help,
      "Signature help"
    )

    -- Refactoring

    bind("n", "<leader>rn", lsp.buf.rename, "Rename symbol")

    bind(
      { "n", "x" },
      "<leader>ca",
      lsp.buf.code_action,
      "Code action"
    )

    -- Symbols

    bind(
      "n",
      "<leader>ds",
      lsp.buf.document_symbol,
      "Document symbols"
    )

    bind(
      "n",
      "<leader>ws",
      lsp.buf.workspace_symbol,
      "Workspace symbols"
    )

    -- Diagnostics

    bind(
      "n",
      "<leader>cd",
      diagnostic.open_float,
      "Line diagnostics"
    )

    bind("n", "[d", function()
      diagnostic.jump({
        count = -1,
        on_jump = function(_, bufnr)
          diagnostic.open_float({ bufnr = bufnr })
        end,
      })
    end, "Previous diagnostic")

    bind("n", "]d", function()
      diagnostic.jump({
        count = 1,
        on_jump = function(_, bufnr)
          diagnostic.open_float({ bufnr = bufnr })
        end,
      })
    end, "Next diagnostic")

    bind(
      "n",
      "<leader>dl",
      diagnostic.setloclist,
      "Diagnostic list"
    )

    -- Inlay hints

    bind("n", "<leader>ih", function()
      local clients = lsp.get_clients({
        bufnr = buf,
        method = "textDocument/inlayHint",
      })

      if #clients == 0 then
        vim.notify(
          "No attached server supports inlay hints",
          vim.log.levels.WARN
        )

        return
      end

      local enabled = lsp.inlay_hint.is_enabled({
        bufnr = buf,
      })

      lsp.inlay_hint.enable(not enabled, {
        bufnr = buf,
      })
    end, "Toggle inlay hints")

    -- Native completion

    if client:supports_method("textDocument/completion", buf) then
      vim.bo[buf].omnifunc = "v:lua.vim.lsp.omnifunc"
    end
  end,
})

-- Language servers

local servers = {
  ts_ls = "typescript-language-server",
  html = "vscode-html-language-server",
  cssls = "vscode-css-language-server",
  jsonls = "vscode-json-language-server",
  tailwindcss = "tailwindcss-language-server",
  bashls = "bash-language-server",
  yamlls = "yaml-language-server",
  emmet = "emmet-language-server",
  dockerls = "docker-langserver",
  biome = "biome",
}

-- Enable installed servers

for name, executable in pairs(servers) do
  if path.executable(executable) then
    lsp.enable(name)
  else
    vim.notify(
      "LSP executable missing: " .. executable,
      vim.log.levels.WARN
    )
  end
end
