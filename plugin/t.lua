-- Neovim detects `.t` as TADS by default; claim it. This lives in plugin/
-- rather than ftdetect/ because ftdetect/ is only read when filetype detection
-- is first enabled, which may happen before this directory joins 'runtimepath'.
vim.filetype.add({ extension = { t = "t" } })

vim.lsp.enable("t")

-- `:TInstallParser [t]` installs T's tree-sitter parser and highlight
-- queries, those of the `t` on $PATH or of the one at `t`, such as a t-lang
-- checkout's. Opening a T file does it for you; see lua/t_lang/parser.lua.
vim.api.nvim_create_user_command("TInstallParser", function(opts)
  require("t_lang.parser").install(opts.args ~= "" and vim.fs.normalize(opts.args) or nil)
end, { nargs = "?", complete = "file", desc = "Install the tree-sitter parser for T" })
