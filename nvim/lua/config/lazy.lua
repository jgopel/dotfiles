--==============================================================================
-- Bootstrap lazy.nvim
--==============================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
-- Home Manager makes ~/.config/nvim read-only; keep lazy.nvim's generated
-- lockfile in XDG state (~/.local/state/nvim/lazy-lock.json) so :Lazy update
-- can write to it.
local lazy_lockfile = vim.fn.stdpath("state") .. "/lazy-lock.json"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

--==============================================================================
-- Periodic plugin updates
--==============================================================================
local lazy_sync_interval = 7 * 24 * 60 * 60
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    if #vim.api.nvim_list_uis() == 0 then
      return
    end
    local stat = (vim.uv or vim.loop).fs_stat(lazy_lockfile)
    if stat and (os.time() - stat.mtime.sec) > lazy_sync_interval then
      require("lazy").sync()
    end
  end,
})

--==============================================================================
-- Plugins with lazy.nvim
--==============================================================================
require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
  lockfile = lazy_lockfile,
})
