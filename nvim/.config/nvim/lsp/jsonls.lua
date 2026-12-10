local path = require("utils.path")

return {
  cmd = {
    vim.fs.joinpath(path.node_bin, "vscode-json-language-server"),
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
