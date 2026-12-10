local path = require("utils.path")

return {
  cmd = {
    path.executable("docker-langserver")
      or vim.fs.joinpath(path.node_bin, "docker-langserver"),
    "--stdio",
  },

  filetypes = {
    "dockerfile",
  },

  root_markers = {
    "Dockerfile",
    ".git",
  },
}
