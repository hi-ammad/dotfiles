local opt = vim.opt
local map = vim.keymap.set
local fn = vim.fn
local snippet = vim.snippet

-- Completion sources

opt.autocomplete = true

opt.complete = {
  "o",
  ".",
  "w",
  "b",
}

opt.completeopt = {
  "menu",
  "menuone",
  "noselect",
  "popup",
}

-- Appearance

opt.pumheight = 10
opt.pumblend = 0
opt.winborder = "rounded"

if fn.exists("+pumborder") == 1 then
  opt.pumborder = "rounded"
end

-- Completion and snippet navigation

map({ "i", "s" }, "<Tab>", function()
  if fn.pumvisible() == 1 then
    return "<C-n>"
  end

  if snippet.active({ direction = 1 }) then
    return "<Cmd>lua vim.snippet.jump(1)<CR>"
  end

  return "<Tab>"
end, {
  expr = true,
  silent = true,
  desc = "Next completion or snippet placeholder",
})

map({ "i", "s" }, "<S-Tab>", function()
  if fn.pumvisible() == 1 then
    return "<C-p>"
  end

  if snippet.active({ direction = -1 }) then
    return "<Cmd>lua vim.snippet.jump(-1)<CR>"
  end

  return "<S-Tab>"
end, {
  expr = true,
  silent = true,
  desc = "Previous completion or snippet placeholder",
})
