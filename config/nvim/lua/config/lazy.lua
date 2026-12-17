local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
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

require("lazy").setup({
  spec = {
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    { import = "lazyvim.plugins.extras.lang.python" },
    { import = "lazyvim.plugins.extras.lang.dotnet" },
    { import = "plugins" },
  },
  defaults = {
    lazy = false,
    version = false,
    autocmds = true,
    keymaps = true,
  },
  install = { colorscheme = { "tokyonight", "habamax" } },
  checker = { enabled = false },
  rocks = { enabled = false },
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
  -- The config dir is a read-only Nix store path, so the lockfile lives in the repo checkout
  -- (writable, tracked in git); falls back to local state if the repo isn't at /etc/nixos.
  lockfile = vim.uv.fs_stat("/etc/nixos/config/nvim") and "/etc/nixos/config/nvim/lazy-lock.json"
    or vim.fn.stdpath("state") .. "/lazy-lock.json",
})
