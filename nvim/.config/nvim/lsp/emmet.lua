local path = require("utils.path")

return {
  cmd = {
    path.executable("emmet-language-server")
      or vim.fs.joinpath(path.node_bin, "emmet-language-server"),
    "--stdio",
  },

  filetypes = {
    "html",
    "css",
    "scss",
    "less",
    "javascriptreact",
    "typescriptreact",
  },

  root_markers = {
    "package.json",
    ".git",
  },

  init_options = {
    showExpandedAbbreviation = "always",
    showAbbreviationSuggestions = true,
    showSuggestionsAsSnippets = true,
  },
}
