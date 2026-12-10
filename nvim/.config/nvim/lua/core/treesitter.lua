local ts = vim.treesitter
local api = vim.api
local path = require("utils.path")

-- Runtime resources

vim.opt.runtimepath:append(path.data)

-- Filetype to parser mappings

ts.language.register("javascript", "javascriptreact")
ts.language.register("tsx", "typescriptreact")
ts.language.register("bash", "sh")

-- Tree-sitter lifecycle

local group = api.nvim_create_augroup("NativeTreesitter", {
  clear = true,
})

api.nvim_create_autocmd("FileType", {
  group = group,
  desc = "Enable native Tree-sitter highlighting",

  callback = function(event)
    local buf = event.buf
    local lang = ts.language.get_lang(vim.bo[buf].filetype)

    if not lang then
      return
    end

    -- Load the language parser

    local ok, loaded, err = pcall(ts.language.add, lang)

    if not ok then
      vim.notify(
        "Tree-sitter parser error: " .. lang .. "\n" .. tostring(loaded),
        vim.log.levels.WARN
      )

      return
    end

    if not loaded then
      return
    end

    -- Validate highlighting queries

    local valid, query = pcall(
      ts.query.get,
      lang,
      "highlights"
    )

    if not valid then
      vim.notify(
        "Tree-sitter query error: " .. lang .. "\n" .. tostring(query),
        vim.log.levels.WARN
      )

      return
    end

    if not query then
      return
    end

    -- Start syntax highlighting

    local started, start_error = pcall(ts.start, buf, lang)

    if not started then
      vim.notify(
        "Tree-sitter startup error: " .. lang .. "\n" .. tostring(start_error),
        vim.log.levels.WARN
      )
    end
  end,
})
