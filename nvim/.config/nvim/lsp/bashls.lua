local path = require("utils.path")

return {
  cmd = {
    path.executable("bash-language-server")
      or vim.fs.joinpath(path.node_bin, "bash-language-server"),
    "start",
  },

  filetypes = {
    "sh",
  },

  root_markers = {
    ".git",
  },

  settings = {
    bashIde = {
      globPattern = "**/*@(.sh|.bash)",
    },
  },
}
