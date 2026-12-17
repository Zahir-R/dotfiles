-- Flash (s / S jumps) comes with LazyVim. Harpoon pins a few files per project for instant switching.
-- The pinned list is per project (cwd + git branch) and stored locally in stdpath("data")/harpoon.
local keys = {
  {
    "<leader>H",
    function()
      require("harpoon"):list():add()
    end,
    desc = "Harpoon file (pin)",
  },
  {
    "<leader>h",
    function()
      local harpoon = require("harpoon")
      harpoon.ui:toggle_quick_menu(harpoon:list())
    end,
    desc = "Harpoon menu",
  },
}
for i = 1, 5 do
  keys[#keys + 1] = {
    "<leader>" .. i,
    function()
      require("harpoon"):list():select(i)
    end,
    desc = "Harpoon file " .. i,
  }
end

return {
  "ThePrimeagen/harpoon",
  branch = "harpoon2",
  dependencies = { "nvim-lua/plenary.nvim" },
  keys = keys,
  opts = {
    settings = { save_on_toggle = true, sync_on_ui_close = true },
  },
}
