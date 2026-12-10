local path = require("utils.path")

return {
  cmd = {
    path.executable("vscode-css-language-server")
      or vim.fs.joinpath(path.node_bin, "vscode-css-language-server"),
    "--stdio",
  },

  filetypes = {
    "css",
    "scss",
    "less",
  },

  root_markers = {
    "package.json",
    ".git",
  },

  settings = {
    css = {
      validate = true,
    },

    scss = {
      validate = true,
    },

    less = {
      validate = true,
    },
  },
}
