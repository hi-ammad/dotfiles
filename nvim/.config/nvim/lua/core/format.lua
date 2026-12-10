local api = vim.api
local lsp = vim.lsp
local map = vim.keymap.set

local function format(buf, silent)
  local clients = lsp.get_clients({
    bufnr = buf,
    name = "biome",
    method = "textDocument/formatting",
  })

  if #clients == 0 then
    if not silent then
      vim.notify(
        "No Biome formatter attached to this buffer",
        vim.log.levels.WARN
      )
    end

    return
  end

  lsp.buf.format({
    bufnr = buf,
    id = clients[1].id,
    async = false,
    timeout_ms = 3000,
  })
end

-- Format on save

local group = api.nvim_create_augroup("NativeFormat", {
  clear = true,
})

api.nvim_create_autocmd("BufWritePre", {
  group = group,
  desc = "Format buffer before saving",

  callback = function(event)
    if vim.b[event.buf].autoformat == false then
      return
    end

    format(event.buf, true)
  end,
})

-- Manual formatting

map("n", "<leader>cf", function()
  format(api.nvim_get_current_buf(), false)
end, {
  desc = "Format buffer",
})

-- Toggle format on save

map("n", "<leader>uf", function()
  local enabled = vim.b.autoformat == false

  vim.b.autoformat = enabled

  vim.notify(
    "Autoformat: " .. (enabled and "ON" or "OFF")
  )
end, {
  desc = "Toggle autoformat",
})
