local path = require("utils.path")

return {
  cmd = {
    path.executable("tailwindcss-language-server")
      or vim.fs.joinpath(path.node_bin, "tailwindcss-language-server"),
    "--stdio",
  },

  filetypes = {
    "html",
    "css",
    "scss",
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
  },

  root_markers = {
    {
      "tailwind.config.js",
      "tailwind.config.ts",
      "tailwind.config.cjs",
      "tailwind.config.mjs",
    },
    "package.json",
  },

  workspace_required = true,

  settings = {
    tailwindCSS = {
      validate = true,

      classAttributes = {
        "class",
        "className",
        "ngClass",
        "class:list",
      },

      lint = {
        cssConflict = "warning",
        invalidApply = "error",
        invalidConfigPath = "error",
        invalidScreen = "error",
        invalidTailwindDirective = "error",
        invalidVariant = "error",
        recommendedVariantOrder = "warning",
      },
    },
  },
}
