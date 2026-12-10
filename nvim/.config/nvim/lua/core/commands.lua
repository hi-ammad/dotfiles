local api = vim.api
local fn = vim.fn
local command = api.nvim_create_user_command
local path = require("utils.path")

-- Open Neovim configuration
command("Config", function()
  vim.cmd.edit(
    fn.fnameescape(vim.fs.joinpath(path.config, "init.lua"))
  )
end, {
  desc = "Open Neovim configuration",
})

-- Show Neovim directories
command("Paths", function()
  vim.print({
    config = path.config,
    data = path.data,
    state = path.state,
    cache = path.cache,
    tools = path.tools,
    parsers = path.parsers,
  })
end, {
  desc = "Show Neovim directories",
})

-- Copy current file path
command("CopyPath", function()
  local filename = api.nvim_buf_get_name(0)

  if filename == "" or vim.bo.buftype ~= "" then
    vim.notify("No regular file path available", vim.log.levels.WARN)
    return
  end

  fn.setreg("+", filename)

  vim.notify("Copied: " .. filename)
end, {
  desc = "Copy current file path",
})

-- Remove trailing whitespace
command("TrimWhitespace", function(opts)
  if not vim.bo.modifiable then
    vim.notify("Buffer is not modifiable", vim.log.levels.WARN)
    return
  end

  local view = fn.winsaveview()

  local ok, err = pcall(vim.cmd, string.format(
    "keeppatterns %d,%ds/\\s\\+$//e",
    opts.line1,
    opts.line2
  ))

  fn.winrestview(view)

  if not ok then
    vim.notify(tostring(err), vim.log.levels.ERROR)
  end
end, {
  range = "%",
  desc = "Remove trailing whitespace",
})

-- Open terminal in bottom split
command("Term", function(opts)
  vim.cmd("botright 12new")

  if opts.args == "" then
    vim.cmd.terminal()
  else
    vim.cmd.terminal(opts.args)
  end

  vim.cmd.startinsert()
end, {
  nargs = "*",
  complete = "shellcmd",
  desc = "Open terminal",
})
