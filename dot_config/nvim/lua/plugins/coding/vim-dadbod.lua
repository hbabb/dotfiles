return {
  "kristijanhusak/vim-dadbod-ui",

  dependencies = {
    {
      "tpope/vim-dadbod",
      lazy = true,
    },
    {
      "kristijanhusak/vim-dadbod-completion",
      ft = { "sql", "mysql", "plsql" },
      lazy = true,
    },
  },

  cmd = {
    "DBUI",
    "DBUIToggle",
    "DBUIAddConnection",
    "DBUIFindBuffer",
  },

  init = function()
    vim.g.db_ui_use_nerd_fonts = 1
    vim.g.db_ui_winwidth = 40
    vim.g.db_ui_save_location = vim.fn.stdpath("data") .. "/db_ui"

    -- Require explicit query execution
    vim.g.db_ui_execute_on_save = 0
    vim.g.db_ui_auto_execut_table_helpers = 0
  end,

  keys = {
    {
      "<leader>md",
      "<cmd>DBUIToggle<cr>",
      desc = "Toggle Database Explorer",
    },
    {
      "<leader>ma",
      "<cmd>DBUIAddConnection<cr>",
      desc = "Find Database Connection",
    },
    {
      "<leader>mf",
      "<cmd>DBUIFindBuffer<cr>",
      desc = "Find Database Buffer",
    },
  },
}
