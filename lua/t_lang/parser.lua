-- T's tree-sitter parser and highlight queries, installed into Neovim's
-- `site` directory by `t tree-sitter`. A `t` carries those of its own build
-- and leaves them alone if they're already there, so it runs on the first T
-- file of every session.

local M = {}

local site = vim.fn.stdpath("data") .. "/site"
local so = site .. "/parser/t.so"

local function notify(msg, level)
  vim.notify("T: " .. msg, level)
end

-- Whether this Neovim has loaded a parser for T.
local function loaded()
  return vim._ts_has_language ~= nil and vim._ts_has_language("t")
end

-- Neovim caches what's on 'runtimepath', and leaves out `site` if it didn't
-- exist at startup: setting the option again refreshes both, so newly
-- installed queries are found.
local function refresh_runtimepath()
  if not vim.tbl_contains(vim.opt.runtimepath:get(), site) then
    vim.opt.runtimepath:append(site)
  else
    vim.o.runtimepath = vim.o.runtimepath
  end
end

-- Runs `t tree-sitter` with the `t` at `t`. Returns whether it worked, having
-- said why not, and whether the parser changed.
local function write(t)
  -- It renames a new parser over the old one, so a new inode means it
  -- changed.
  local before = vim.uv.fs_stat(so)
  local ok, r = pcall(function()
    return vim.system({ t, "tree-sitter", site }, { text = true }):wait()
  end)
  if not ok or r.code ~= 0 then
    local why = not ok and tostring(r) or r.stderr
    -- A `t` older than 0.24.0 has no `t tree-sitter`: it prints its usage
    -- and exits 2.
    if ok and r.code == 2 then
      why = "`" .. t .. "` is too old to have `t tree-sitter`: update it"
    end
    notify("installing the tree-sitter parser failed: " .. why, vim.log.levels.ERROR)
    return false
  end
  local after = vim.uv.fs_stat(so)
  local changed = not before or not after or before.ino ~= after.ino
  if changed then
    refresh_runtimepath()
  end
  return true, changed
end

local checked = false

--- Installs the parser and queries of the `t` on $PATH, the first time it's
--- called, unless `vim.g.t_lang_auto_install` is false.
function M.ensure()
  if checked or vim.g.t_lang_auto_install == false or vim.fn.executable("t") == 0 then
    return
  end
  checked = true
  local was_loaded = loaded()
  local ok, changed = write("t")
  if ok and changed and was_loaded then
    notify("installed a new tree-sitter parser; restart Neovim to use it")
  end
end

--- Installs the parser and queries of `t`, by default the `t` on $PATH, and
--- highlights the T buffers already open with them. They're kept until a
--- later session has the `t` on $PATH install its own.
---@param t string?
function M.install(t)
  local was_loaded = loaded()
  local ok, changed = write(t or "t")
  if not ok then
    return
  end
  -- Or the next T file opened would put back those of the `t` on $PATH.
  checked = true
  -- A loaded parser can't be swapped for another, so that takes a restart.
  if was_loaded then
    local restart = changed and "; restart Neovim to use the new parser" or ""
    notify("installed the tree-sitter parser" .. restart)
    return
  end
  vim.treesitter.language.add("t", { path = so })
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].filetype == "t" then
      pcall(vim.treesitter.start, buf)
    end
  end
  notify("installed the tree-sitter parser")
end

return M
