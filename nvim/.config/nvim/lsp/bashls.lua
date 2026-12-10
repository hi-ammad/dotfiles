local path = require("utils.path")

return {
  cmd = {
    vim.fs.joinpath(path.node_bin, "bash-language-server"),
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
