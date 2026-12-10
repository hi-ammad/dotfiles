local api = vim.api
local map = vim.keymap.set
local icons = require("core.icons")

-- Configuration
vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 3
vim.g.netrw_browse_split = 4
vim.g.netrw_altv = 1
vim.g.netrw_winsize = 25
vim.g.netrw_keepdir = 1
vim.g.netrw_list_hide = ""
vim.g.netrw_hide = 0

local group = api.nvim_create_augroup("NativeNetrw", {
  clear = true,
})

local ns = api.nvim_create_namespace("NativeNetrwIcons")
local pending = {}

-- Render file icons
local function render(buf)
  if not api.nvim_buf_is_valid(buf)
    or not api.nvim_buf_is_loaded(buf)
    or vim.bo[buf].filetype ~= "netrw"
  then
    return
  end

  api.nvim_buf_clear_namespace(buf, ns, 0, -1)

  local lines = api.nvim_buf_get_lines(buf, 0, -1, false)

  for row, line in ipairs(lines) do
    local prefix = line:match("^[|%s]*") or ""
    local name = line:sub(#prefix + 1)

    if name ~= "" then
      local is_directory = name:sub(-1) == "/"
      name = name:gsub("[/*@=|]$", "")

      local icon, hl = icons.get(name, is_directory)

      api.nvim_buf_set_extmark(buf, ns, row - 1, #prefix, {
        virt_text = {
          { icon .. " ", hl },
        },
        virt_text_pos = "inline",
        hl_mode = "combine",
      })

      api.nvim_buf_set_extmark(buf, ns, row - 1, #prefix, {
        end_col = #line,
        hl_group = hl,
        priority = 200,
      })
    end
  end
end

-- Coalesce repeated icon refresh requests
local function schedule_render(buf)
  if pending[buf] then
    return
  end

  pending[buf] = true

  vim.schedule(function()
    pending[buf] = nil
    render(buf)
  end)
end

-- Maintain sidebar width
local function resize(win)
  local width = math.max(1, math.floor(vim.o.columns * 0.25))
  api.nvim_win_set_width(win, width)
end

-- Toggle left sidebar
map("n", "<leader>e", "<cmd>Lexplore!<CR>", {
  silent = true,
  desc = "Toggle file explorer",
})

-- Configure explorer
api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "netrw",

  callback = function(ev)
    local buf = ev.buf

    vim.bo[buf].buflisted = false

    vim.wo.number = false
    vim.wo.relativenumber = false
    vim.wo.signcolumn = "no"
    vim.wo.cursorline = true
    vim.wo.cursorcolumn = false
    vim.wo.wrap = false
    vim.wo.list = false
    vim.wo.spell = false
    vim.wo.winfixwidth = true

    vim.schedule(function()
      if not api.nvim_buf_is_valid(buf) then
        return
      end

      map("n", "q", "<cmd>close<CR>", {
        buf = buf,
        silent = true,
        desc = "Close explorer",
      })

      map("n", "<C-l>", function()
        require("core.tmux").navigate("l")
      end, {
        buf = buf,
        desc = "Focus right window",
      })

      map("n", "<C-r>", "<Plug>NetrwRefresh", {
        buf = buf,
        desc = "Refresh explorer",
      })

      schedule_render(buf)
    end)
  end,
})

-- Refresh icons when tree changes
api.nvim_create_autocmd({
  "BufEnter",
  "BufWinEnter",
  "TextChanged",
}, {
  group = group,

  callback = function(ev)
    if api.nvim_buf_is_valid(ev.buf)
      and vim.bo[ev.buf].filetype == "netrw"
    then
      schedule_render(ev.buf)
    end
  end,
})

-- Resize explorer with terminal
api.nvim_create_autocmd("VimResized", {
  group = group,

  callback = function()
    local windows = api.nvim_tabpage_list_wins(0)

    if #windows < 2 then
      return
    end

    for _, win in ipairs(windows) do
      local buf = api.nvim_win_get_buf(win)
      local config = api.nvim_win_get_config(win)

      if config.relative == ""
        and vim.bo[buf].filetype == "netrw"
      then
        resize(win)
      end
    end
  end,
})
