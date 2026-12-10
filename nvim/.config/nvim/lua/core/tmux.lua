local M = {}

local api = vim.api

local directions = {
  h = { tmux = "-L", name = "left" },
  j = { tmux = "-D", name = "down" },
  k = { tmux = "-U", name = "up" },
  l = { tmux = "-R", name = "right" },
}

local function inside_tmux()
  return vim.env.TMUX ~= nil
    and vim.env.TMUX_PANE ~= nil
    and vim.fn.executable("tmux") == 1
end

function M.navigate(direction)
  local target = directions[direction]

  if not target then
    return
  end

  local current = api.nvim_get_current_win()
  local config = api.nvim_win_get_config(current)

  -- Do not leave floating windows unexpectedly
  if config.relative ~= "" then
    return
  end

  -- Prefer Neovim window navigation
  vim.cmd.wincmd(direction)

  if api.nvim_get_current_win() ~= current then
    return
  end

  -- Outside Tmux, normal Neovim navigation is enough
  if not inside_tmux() then
    return
  end

  -- Navigate to the adjacent Tmux pane
  local ok, err = pcall(vim.system, {
    "tmux",
    "select-pane",
    "-t",
    vim.env.TMUX_PANE,
    target.tmux,
  }, { text = true })

  if not ok then
    vim.notify(tostring(err), vim.log.levels.ERROR)
  end
end

for key, direction in pairs(directions) do
  vim.keymap.set("n", "<C-" .. key .. ">", function()
    M.navigate(key)
  end, {
    silent = true,
    desc = "Navigate " .. direction.name,
  })
end

return M
