local path = require("utils.path")

return {
  cmd = {
    path.executable("yaml-language-server")
      or vim.fs.joinpath(path.node_bin, "yaml-language-server"),
    "--stdio",
  },

  filetypes = {
    "yaml",
    "yaml.docker-compose",
    "yaml.gitlab",
  },

  root_markers = {
    ".git",
  },

  settings = {
    yaml = {
      validate = true,
      hover = true,
      completion = true,

      format = {
        enable = false,
      },

      schemaStore = {
        enable = false,
      },
    },
  },
}
