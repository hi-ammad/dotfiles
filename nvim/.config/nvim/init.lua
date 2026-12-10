vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Editor foundation
require("core.options")
require("core.keymaps")
require("core.commands")
require("core.autocmds")

-- Appearance
vim.cmd.colorscheme("native")

-- Navigation
require("core.netrw")
require("core.finder")
require("core.quickfix")
require("core.tmux")

-- Language intelligence
require("core.completion")
require("core.treesitter")
require("core.lsp")

-- Code quality
require("core.lint")
require("core.format")

-- Statusline
require("core.statusline")
