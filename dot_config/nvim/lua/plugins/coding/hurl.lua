return {
  "jellydn/hurl.nvim",
  dependencies = {
    "MunifTanjim/nui.nvim",
    "nvim-treesitter/nvim-treesitter",
  },
  main = "hurl",
  ft = "hurl",
  opts = {
    debug = false,
    show_notifications = true,
    auto_close = true,

    -- Response window
    mode = "split",
    split_position = "right",
    split_size = "50%",

    -- Environment variables
    env_file = { "vars.env" },

    -- Response formatting
    formatters = {
      json = { "jq" },
      html = { "prettierd", "response.html" },
      xml = { "tidy", "-xml", "-i", "-q" },
    },

    mappings = {
      close = "q",
      next_panel = "<C-n>",
      prev_panel = "<C-p>",
    },
  },

  -- stylua: ignore
  keys = {
    { "<leader>R", "", desc = "+api" },
    { "<leader>Rr", "<cmd>HurlRunnerAt<cr>", desc = "Run Request" },
    { "<leader>Ra", "<cmd>HurlRunner<cr>", desc = "Run All Requests" },
    { "<leader>Rl", "<cmd>HurlShowLastResponse<cr>", desc = "Last Response" },
    { "<leader>Rm", "<cmd>HurlToggleMode<cr>", desc = "Toggle Response Mode" },
    { "<leader>Rv", "<cmd>HurlVerbose<cr>", desc = "Verbose Request" },
    { "<leader>Re", "<cmd>HurlSelectEnvFile<cr>", desc = "Select Environment" },
    { "<leader>Rs", "<cmd>HurlManageVariable<cr>", desc = "Manage Variables" },
  },
}
