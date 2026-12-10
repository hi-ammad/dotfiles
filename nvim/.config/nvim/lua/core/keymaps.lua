local map = vim.keymap.set

-- General
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Close window" })
map("n", "<leader>Q", "<cmd>qa<CR>", { desc = "Quit Neovim" })
map("n", "<C-a>", "ggVG", { desc = "Select all" })

-- Window navigation

-- Window management
map("n", "<leader>sv", "<cmd>vsplit<CR>", { desc = "Vertical split" })
map("n", "<leader>sh", "<cmd>split<CR>", { desc = "Horizontal split" })
map("n", "<leader>se", "<C-w>=", { desc = "Equalize windows" })
map("n", "<leader>sx", "<cmd>close<CR>", { desc = "Close split" })

-- Window resizing
map("n", "<leader>rk", "<cmd>resize +2<CR>", { desc = "Increase height" })
map("n", "<leader>rj", "<cmd>resize -2<CR>", { desc = "Decrease height" })
map("n", "<leader>rh", "<cmd>vertical resize -2<CR>", { desc = "Decrease width" })
map("n", "<leader>rl", "<cmd>vertical resize +2<CR>", { desc = "Increase width" })

-- Buffers
map("n", "<S-l>", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<S-h>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })

map("n", "<leader>bd", function()
  require("utils.buffer").delete()
end, { desc = "Delete buffer without closing window" })

-- Tabpages
map("n", "<leader>tn", "<cmd>tabnew<CR>", { desc = "New tab" })
map("n", "<leader>tx", "<cmd>tabclose<CR>", { desc = "Close tab" })
map("n", "<leader>tl", "<cmd>tabnext<CR>", { desc = "Next tab" })
map("n", "<leader>th", "<cmd>tabprevious<CR>", { desc = "Previous tab" })

-- Scrolling
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll down centered" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll up centered" })

-- Search
map("n", "n", "nzzzv", { desc = "Next search match" })
map("n", "N", "Nzzzv", { desc = "Previous search match" })

-- Visual indentation
map("x", "<", "<gv", { desc = "Indent left" })
map("x", ">", ">gv", { desc = "Indent right" })

-- Move selected lines
map("x", "J", ":move '>+1<CR>gv=gv", {
  silent = true,
  desc = "Move lines down",
})

map("x", "K", ":move '<-2<CR>gv=gv", {
  silent = true,
  desc = "Move lines up",
})

-- Registers
map("x", "<leader>p", '"_dP', { desc = "Paste without replacing register" })
map({ "n", "x" }, "<leader>d", '"_d', { desc = "Delete without yanking" })

-- Terminal
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
