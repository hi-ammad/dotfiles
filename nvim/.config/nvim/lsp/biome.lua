local path = require("utils.path")

return {
  cmd = function(dispatchers, config)
    local executable = path.resolve(
      "biome",
      config.root_dir
    )

    if not executable then
      error("Biome executable is not installed")
    end

    return vim.lsp.rpc.start(
      { executable, "lsp-proxy" },
      dispatchers,
      { cwd = config.root_dir }
    )
  end,

  filetypes = {
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
    "json",
    "jsonc",
    "css",
    "graphql",
  },

  root_markers = {
    { "biome.json", "biome.jsonc" },
  },

  workspace_required = true,
}
