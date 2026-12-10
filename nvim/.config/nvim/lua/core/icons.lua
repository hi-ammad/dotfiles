local M = {}

local colors = {
  blue = "#7aa2f7",
  cyan = "#7dcfff",
  green = "#9ece6a",
  purple = "#bb9af7",
  orange = "#ff9e64",
  yellow = "#e0af68",
  red = "#f7768e",
  muted = "#565f89",
  text = "#c0caf5",
}

local extensions = {
  js   = { "", "yellow" },
  mjs  = { "", "yellow" },
  ts   = { "", "blue" },
  jsx  = { "", "cyan" },
  tsx  = { "", "cyan" },
  json = { "", "purple" },
  lua  = { "", "blue" },
  py   = { "", "yellow" },
  html = { "", "orange" },
  css  = { "", "blue" },
  md   = { "", "text" },
  sh   = { "", "green" },
  yaml = { "", "purple" },
  yml  = { "", "purple" },
  toml = { "", "purple" },
  png  = { "", "purple" },
  jpg  = { "", "purple" },
  svg  = { "", "purple" },
  zip  = { "", "red" },
}

local filenames = {
  [".env"]          = { "", "purple" },
  [".gitignore"]    = { "", "muted" },
  ["package.json"]  = { "", "green" },
  ["bun.lock"]      = { "", "muted" },
  ["tsconfig.json"] = { "", "blue" },
  ["Dockerfile"]    = { "󰡨", "cyan" },
  ["README.md"]     = { "", "text" },
}

local function highlights()
  for name, color in pairs(colors) do
    vim.api.nvim_set_hl(0, "NativeIcon_" .. name, {
      fg = color,
    })
  end
end

function M.get(path, is_directory)
  local name = vim.fs.basename(path) or ""
  local extension = name:match("%.([^%.]+)$")

  local entry

  if is_directory then
    entry = { "", "blue" }
  else
    entry = filenames[name]
      or extensions[(extension or ""):lower()]
      or { "󰈔", "text" }
  end

  return entry[1], "NativeIcon_" .. entry[2]
end

highlights()

vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("NativeIcons", {
    clear = true,
  }),
  callback = highlights,
})

return M
