local api = vim.api
local lsp = vim.lsp
local map = vim.keymap.set

local function action(kind)
  local clients = lsp.get_clients({
    bufnr = 0,
    name = "biome",
    method = "textDocument/codeAction",
  })

  if #clients == 0 then
    vim.notify(
      "No Biome code action provider attached",
      vim.log.levels.WARN
    )

    return
  end

  lsp.buf.code_action({
    context = {
      only = { kind },
    },

    filter = function(_, client_id)
      local client = lsp.get_client_by_id(client_id)

      return client ~= nil and client.name == "biome"
    end,

    apply = true,
  })
end

local function fix_all()
  action("source.fixAll.biome")
end

local function organize_imports()
  action("source.organizeImports.biome")
end

-- Keymaps

map("n", "<leader>cl", fix_all, {
  desc = "Fix lint errors",
})

map("n", "<leader>co", organize_imports, {
  desc = "Organize imports",
})

-- Commands

api.nvim_create_user_command("LintFix", fix_all, {
  desc = "Apply safe Biome fixes",
})
