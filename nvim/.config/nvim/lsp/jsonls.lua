local path = require("utils.path")

return {
  cmd = {
    path.executable("vscode-json-language-server")
      or vim.fs.joinpath(path.node_bin, "vscode-json-language-server"),
    "--stdio",
  },

  filetypes = {
    "json",
    "jsonc",
  },

  root_markers = {
    "package.json",
    ".git",
  },

  init_options = {
    provideFormatter = false,
  },

  settings = {
    json = {
      validate = {
        enable = true,
      },
    },
  },
}
