local path = require("utils.path")

return {
  cmd = {
    path.executable("vscode-html-language-server")
      or vim.fs.joinpath(path.node_bin, "vscode-html-language-server"),
    "--stdio",
  },

  filetypes = { "html" },

  root_markers = {
    "package.json",
    ".git",
  },

  init_options = {
    provideFormatter = false,
  },
}
