return {
  "suketa/nvim-dap-ruby",
  ft = "ruby",
  dependencies = {
    "nvim-dap",
  },

  config = function()
    require("dap-ruby").setup()
  end,
}
