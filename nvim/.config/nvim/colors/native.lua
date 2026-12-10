local api = vim.api

vim.o.background = "dark"
vim.cmd.highlight("clear")

if vim.fn.exists("syntax_on") == 1 then
  vim.cmd.syntax("reset")
end

vim.g.colors_name = "native"

-- Palette

local c = {
  bg = "#1a1b26",
  surface = "#24283b",
  selection = "#292e42",
  border = "#414868",

  fg = "#c0caf5",
  secondary = "#a9b1d6",
  muted = "#9aa5ce",
  subtle = "#565f89",

  blue = "#7aa2f7",
  cyan = "#7dcfff",
  green = "#9ece6a",
  purple = "#bb9af7",
  orange = "#ff9e64",
  yellow = "#e0af68",
  red = "#f7768e",

  diff_add = "#20352f",
  diff_change = "#343126",
  diff_delete = "#382930",
}

-- Highlight definitions

local groups = {
  -- Editor

  Normal = { fg = c.fg, bg = "NONE" },
  Cursor = { fg = c.bg, bg = c.blue },
  CursorLine = { bg = c.surface },
  LineNr = { fg = c.subtle },
  CursorLineNr = { fg = c.blue, bold = true },
  SignColumn = { bg = "NONE" },
  FoldColumn = { fg = c.muted, bg = "NONE" },
  Folded = { fg = c.muted, bg = c.surface },
  NonText = { fg = c.subtle },
  EndOfBuffer = { fg = c.bg, bg = "NONE" },
  Conceal = { fg = c.muted },

  -- Windows

  WinSeparator = { fg = c.border },
  NormalFloat = { fg = c.fg, bg = c.surface },
  FloatBorder = { fg = c.border, bg = c.surface },
  FloatTitle = { fg = c.blue, bg = c.surface, bold = true },
  FloatFooter = { fg = c.muted, bg = c.surface },

  -- Picker

  PickerActiveBorder = { fg = c.blue, bg = c.surface },
  PickerSelection = { bg = c.selection },
  PickerMatch = { fg = c.yellow, bold = true },

  -- Search and selection

  Search = { fg = c.bg, bg = c.yellow },
  IncSearch = { fg = c.bg, bg = c.orange },
  Visual = { bg = c.selection },
  MatchParen = { fg = c.cyan, bg = c.selection, bold = true },

  -- Completion

  Pmenu = { fg = c.fg, bg = c.surface },
  PmenuSel = { fg = c.fg, bg = c.selection },
  PmenuSbar = { bg = c.surface },
  PmenuThumb = { bg = c.subtle },
  PmenuKind = { fg = c.purple, bg = c.surface },
  PmenuKindSel = { fg = c.purple, bg = c.selection },
  PmenuExtra = { fg = c.muted, bg = c.surface },
  PmenuExtraSel = { fg = c.secondary, bg = c.selection },
  PmenuMatch = { fg = c.blue, bold = true },
  PmenuMatchSel = { fg = c.cyan, bold = true },
  SnippetTabstop = { bg = c.selection },

  -- Statusline

  StatusLine = { fg = c.fg, bg = c.surface },
  StatusLineNC = { fg = c.muted, bg = c.bg },

  StatusNormal = { fg = c.bg, bg = c.blue, bold = true },
  StatusInsert = { fg = c.bg, bg = c.green, bold = true },
  StatusVisual = { fg = c.bg, bg = c.purple, bold = true },
  StatusReplace = { fg = c.bg, bg = c.red, bold = true },
  StatusCommand = { fg = c.bg, bg = c.cyan, bold = true },

  StatusGit = { fg = c.secondary, bg = c.selection },
  StatusModified = { fg = c.yellow, bg = c.surface, bold = true },
  StatusError = { fg = c.red, bg = c.surface },
  StatusWarning = { fg = c.yellow, bg = c.surface },
  StatusInfo = { fg = c.blue, bg = c.surface },
  StatusHint = { fg = c.cyan, bg = c.surface },
  StatusLsp = { fg = c.green, bg = c.surface },
  StatusMuted = { fg = c.muted, bg = c.surface },
  StatusPosition = { fg = c.fg, bg = c.selection },

  -- Native UI

  TabLine = { fg = c.muted, bg = c.bg },
  TabLineSel = { fg = c.blue, bg = c.surface },
  TabLineFill = { bg = c.bg },
  WinBar = { fg = c.secondary, bg = c.bg },
  Directory = { fg = c.blue },
  Title = { fg = c.blue, bold = true },
  ErrorMsg = { fg = c.red },
  WarningMsg = { fg = c.yellow },
  MoreMsg = { fg = c.green },
  ModeMsg = { fg = c.blue },
  Question = { fg = c.cyan },
  MsgArea = { fg = c.secondary },

  -- Traditional syntax

  Comment = { fg = c.muted, italic = true },
  Constant = { fg = c.orange },
  String = { fg = c.green },
  Identifier = { fg = c.fg },
  Function = { fg = c.blue },
  Statement = { fg = c.purple },
  Operator = { fg = c.cyan },
  Type = { fg = c.cyan },
  Delimiter = { fg = c.secondary },
  SpecialComment = { fg = c.muted },
  Underlined = { fg = c.blue, underline = true },
  Todo = { fg = c.yellow, bold = true },
  Error = { fg = c.red },

  -- Diagnostics

  DiagnosticError = { fg = c.red },
  DiagnosticWarn = { fg = c.yellow },
  DiagnosticInfo = { fg = c.blue },
  DiagnosticHint = { fg = c.cyan },
  DiagnosticOk = { fg = c.green },

  DiagnosticUnderlineError = { undercurl = true, sp = c.red },
  DiagnosticUnderlineWarn = { undercurl = true, sp = c.yellow },
  DiagnosticUnderlineInfo = { undercurl = true, sp = c.blue },
  DiagnosticUnderlineHint = { undercurl = true, sp = c.cyan },
  DiagnosticUnderlineOk = { undercurl = true, sp = c.green },

  DiagnosticVirtualTextError = { fg = c.red, italic = true },
  DiagnosticVirtualTextWarn = { fg = c.yellow, italic = true },
  DiagnosticVirtualTextInfo = { fg = c.blue, italic = true },
  DiagnosticVirtualTextHint = { fg = c.muted, italic = true },
  DiagnosticVirtualTextOk = { fg = c.green, italic = true },

  -- Git and diff

  Added = { fg = c.green },
  Changed = { fg = c.yellow },
  Removed = { fg = c.red },

  DiffAdd = { bg = c.diff_add },
  DiffChange = { bg = c.diff_change },
  DiffDelete = { bg = c.diff_delete },
  DiffText = { bg = c.selection },

  -- Tree-sitter

  ["@variable.builtin"] = { fg = c.cyan },
  ["@variable.parameter"] = { fg = c.orange },
  ["@variable.member"] = { fg = c.secondary },

  ["@property"] = { fg = c.secondary },

  -- HTML / JSX / TSX

  ["@tag"] = { fg = c.blue },
  ["@tag.attribute"] = { fg = c.orange },
  ["@tag.delimiter"] = { fg = c.muted },

  -- Punctuation

  ["@punctuation.delimiter"] = { fg = c.muted },

  -- Markdown

  ["@markup.heading"] = { fg = c.blue, bold = true },
  ["@markup.strong"] = { bold = true },
  ["@markup.italic"] = { italic = true },
  ["@markup.strikethrough"] = { strikethrough = true },
  ["@markup.link.url"] = { fg = c.cyan, underline = true },

  -- LSP semantic modifiers

  ["@lsp.mod.deprecated"] = { strikethrough = true },

  -- LSP UI

  LspInlayHint = { fg = c.muted, italic = true },
  LspCodeLens = { fg = c.muted },
  LspCodeLensSeparator = { fg = c.subtle },
  LspReferenceText = { bg = c.selection },
  LspSignatureActiveParameter = { fg = c.cyan, bold = true },
}

-- Highlight links

local links = {
  -- Editor

  NormalNC = "Normal",
  CursorColumn = "CursorLine",
  ColorColumn = "CursorLine",
  Whitespace = "NonText",

  -- Picker

  PickerNormal = "NormalFloat",
  PickerBorder = "FloatBorder",
  PickerTitle = "FloatTitle",

  -- Search

  CurSearch = "IncSearch",
  VisualNOS = "Visual",

  -- Completion

  PmenuBorder = "FloatBorder",

  -- Statusline

  StatusTerminal = "StatusInsert",
  StatusFile = "StatusLine",
  StatusFiletype = "StatusHint",

  -- Native UI

  WinBarNC = "StatusLineNC",
  QuickFixLine = "Visual",

  -- Traditional syntax

  Character = "String",
  Number = "Constant",
  Boolean = "Constant",
  Float = "Constant",

  Conditional = "Statement",
  Repeat = "Statement",
  Label = "Statement",
  Keyword = "Statement",
  Exception = "Statement",

  PreProc = "Statement",
  Include = "PreProc",
  Define = "PreProc",
  Macro = "PreProc",
  PreCondit = "PreProc",

  StorageClass = "Statement",
  Structure = "Type",
  Typedef = "Type",
  Special = "Type",
  SpecialChar = "Constant",

  -- Diagnostics

  DiagnosticFloatingError = "DiagnosticError",
  DiagnosticFloatingWarn = "DiagnosticWarn",
  DiagnosticFloatingInfo = "DiagnosticInfo",
  DiagnosticFloatingHint = "DiagnosticHint",
  DiagnosticFloatingOk = "DiagnosticOk",

  DiagnosticSignError = "DiagnosticError",
  DiagnosticSignWarn = "DiagnosticWarn",
  DiagnosticSignInfo = "DiagnosticInfo",
  DiagnosticSignHint = "DiagnosticHint",
  DiagnosticSignOk = "DiagnosticOk",

  -- Tree-sitter variables

  ["@variable"] = "Identifier",

  -- Constants

  ["@constant"] = "Constant",
  ["@constant.builtin"] = "Constant",
  ["@constant.macro"] = "Constant",

  -- Literals

  ["@string"] = "String",
  ["@string.escape"] = "Constant",
  ["@string.regexp"] = "Constant",
  ["@string.special"] = "Special",
  ["@character"] = "Character",
  ["@number"] = "Number",
  ["@number.float"] = "Float",
  ["@boolean"] = "Boolean",

  -- Functions

  ["@function"] = "Function",
  ["@function.call"] = "Function",
  ["@function.method"] = "Function",
  ["@function.method.call"] = "Function",
  ["@function.builtin"] = "Special",
  ["@function.macro"] = "Keyword",
  ["@constructor"] = "Type",

  -- Keywords and types

  ["@keyword"] = "Keyword",
  ["@keyword.function"] = "Keyword",
  ["@keyword.return"] = "Keyword",
  ["@keyword.import"] = "Keyword",
  ["@keyword.operator"] = "Operator",
  ["@operator"] = "Operator",

  ["@type"] = "Type",
  ["@type.builtin"] = "Type",
  ["@type.definition"] = "Type",
  ["@module"] = "Type",
  ["@attribute"] = "Constant",

  -- Comments

  ["@comment"] = "Comment",
  ["@comment.todo"] = "Todo",
  ["@comment.error"] = "DiagnosticError",
  ["@comment.warning"] = "DiagnosticWarn",
  ["@comment.note"] = "DiagnosticHint",

  -- HTML / JSX / TSX

  ["@tag.builtin"] = "@tag",

  -- Punctuation

  ["@punctuation"] = "Delimiter",
  ["@punctuation.bracket"] = "Delimiter",
  ["@punctuation.special"] = "Special",

  -- Markdown

  ["@markup.raw"] = "String",
  ["@markup.link"] = "Function",
  ["@markup.link.label"] = "Function",
  ["@markup.quote"] = "Comment",
  ["@markup.list"] = "Constant",
  ["@markup.list.checked"] = "String",
  ["@markup.list.unchecked"] = "SpecialComment",

  -- LSP semantic tokens

  ["@lsp.type.variable"] = "@variable",
  ["@lsp.type.parameter"] = "@variable.parameter",
  ["@lsp.type.property"] = "@property",
  ["@lsp.type.function"] = "@function",
  ["@lsp.type.method"] = "@function.method",

  ["@lsp.type.class"] = "Type",
  ["@lsp.type.interface"] = "Type",
  ["@lsp.type.type"] = "Type",
  ["@lsp.type.typeParameter"] = "Type",
  ["@lsp.type.struct"] = "Type",
  ["@lsp.type.enum"] = "Type",
  ["@lsp.type.enumMember"] = "Constant",
  ["@lsp.type.namespace"] = "@module",

  -- LSP UI

  LspReferenceRead = "LspReferenceText",
  LspReferenceWrite = "LspReferenceText",

  -- Netrw

  netrwDir = "Directory",
  netrwClassify = "Conceal",
  netrwExe = "String",
  netrwLink = "Special",
  netrwSymLink = "Special",
  netrwTreeBar = "NonText",
  netrwPlain = "Identifier",
}

-- Apply definitions first

for name, attributes in pairs(groups) do
  api.nvim_set_hl(0, name, attributes)
end

-- Apply links

for name, target in pairs(links) do
  api.nvim_set_hl(0, name, { link = target })
end

-- Terminal ANSI palette

local terminal = {
  "#15161e",
  c.red,
  c.green,
  c.yellow,
  c.blue,
  c.purple,
  c.cyan,
  c.secondary,

  c.border,
  c.red,
  c.green,
  c.yellow,
  c.blue,
  c.purple,
  c.cyan,
  c.fg,
}

for index, color in ipairs(terminal) do
  vim.g["terminal_color_" .. (index - 1)] = color
end
