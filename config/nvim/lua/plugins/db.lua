-- Database client: vim-dadbod runs queries through each engine's CLI (mysql/mariadb, psql, sqlcmd,
-- sqlite3, ...; installed in home.nix), vim-dadbod-ui is the connection/table browser.
-- Connections are added with :DBUIAddConnection and stored locally in stdpath("data")/dadbod_ui
-- (not tracked: URLs often contain passwords). Per-project: put `vim.g.dbs = {...}` in a
-- git-ignored `.lazy.lua` (see :h dadbod-ui).
local sql_ft = { "sql", "mysql", "plsql" }

return {
  { "tpope/vim-dadbod", cmd = "DB" },

  {
    "kristijanhusak/vim-dadbod-ui",
    dependencies = { "tpope/vim-dadbod" },
    cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
    keys = {
      { "<leader>D", "<cmd>DBUIToggle<cr>", desc = "Database UI" },
    },
    init = function()
      local data = vim.fn.stdpath("data") .. "/dadbod_ui"
      vim.g.db_ui_use_nerd_fonts = 1
      vim.g.db_ui_save_location = data
      vim.g.db_ui_tmp_query_location = data .. "/tmp"
      vim.g.db_ui_execute_on_save = 0 -- run queries explicitly (<leader>S / visual <leader>S)
      vim.g.db_ui_auto_execute_table_helpers = 1
    end,
  },

  -- completion (table/column names) inside .sql buffers
  {
    "kristijanhusak/vim-dadbod-completion",
    ft = sql_ft,
    dependencies = { "tpope/vim-dadbod" },
  },
  {
    "saghen/blink.cmp",
    optional = true,
    dependencies = { "kristijanhusak/vim-dadbod-completion" },
    opts = {
      sources = {
        per_filetype = {
          sql = { "dadbod", "buffer" },
          mysql = { "dadbod", "buffer" },
          plsql = { "dadbod", "buffer" },
        },
        providers = {
          dadbod = { name = "Dadbod", module = "vim_dadbod_completion.blink" },
        },
      },
    },
  },
}
