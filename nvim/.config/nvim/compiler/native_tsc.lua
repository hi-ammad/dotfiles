if vim.b.current_compiler then
  return
end

vim.b.current_compiler = "native_tsc"

vim.opt_local.makeprg =
  "bun run tsc --noEmit --pretty false"

vim.opt_local.errorformat = {
  [[%E%f(%l\,%c): error TS%n: %m]],
  [[%W%f(%l\,%c): warning TS%n: %m]],
  [[%Eerror TS%n: %m]],
  [[%C%\s%#%m]],
  [[%-G%.%#]],
}
