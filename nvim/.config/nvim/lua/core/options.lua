local opt = vim.opt
local path = require("utils.path")

-- General
opt.mouse = "a"
opt.updatetime = 250
opt.timeoutlen = 400
opt.history = 1000
opt.clipboard = "unnamedplus"

-- Appearance
opt.number = true
opt.relativenumber = true
opt.numberwidth = 4
opt.cursorline = true
opt.termguicolors = true
opt.signcolumn = "yes"

-- Statusline and command area
opt.laststatus = 3
opt.cmdheight = 0
opt.showtabline = 0
opt.showmode = false
opt.ruler = false
opt.winbar = ""

-- Indentation
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.autoindent = true
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.inccommand = "split"

-- External search
opt.grepprg = "rg --vimgrep --smart-case"
opt.grepformat = "%f:%l:%c:%m"

-- Scrolling
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.smoothscroll = true

-- Windows
opt.splitright = true
opt.splitbelow = true
opt.equalalways = false

-- Invisible characters
opt.list = true
opt.listchars = {
  tab = "» ",
  trail = "·",
  nbsp = "␣",
  extends = "›",
  precedes = "‹",
}

-- Folding
opt.foldmethod = "manual"
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true

-- Persistent state
for _, directory in ipairs({
  path.undo,
  path.swap,
  path.backup,
}) do
  vim.fn.mkdir(directory, "p")
end

-- Undo
opt.undofile = true
opt.undodir = path.undo
opt.undolevels = 10000

-- Swap
opt.swapfile = false
opt.directory = path.swap .. "//"

-- Backup
opt.backup = false
opt.writebackup = true
opt.backupdir = path.backup .. "//"

-- File handling
opt.autoread = true
opt.hidden = true
opt.confirm = true

-- Security
opt.exrc = false
opt.modeline = false
