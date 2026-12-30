vim.bo.commentstring = "// %s"

-- Four spaces, as `t fmt` indents.
vim.bo.expandtab = true
vim.bo.shiftwidth = 4
vim.bo.softtabstop = 4

-- Pressing Enter (or `o`) in a comment continues it, `///` and `//!` doc
-- comments included, and joining comment lines drops the `//` in between.
vim.bo.comments = "://!,:///,://"
vim.opt_local.formatoptions:append("croqj")

-- Syntax highlighting. The first T file installs the parser of the `t` on
-- $PATH, unless it's there already.
require("t_lang.parser").ensure()
pcall(vim.treesitter.start)
