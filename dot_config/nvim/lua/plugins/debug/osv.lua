return {
  "jbyuki/one-small-step-for-vimkind",
  ft = "lua",
  dependencies = {
    "nvim-dap",
  },

  keys = {
    {
      "<leader>dL",
      function()
        require("osv").launch({ port = 8086 })
      end,
      desc = "Launch Lua Debug Server",
    },
  },

  config = function()
    local dap = require("dap")

    dap.adapters.nlua = function(callback, config)
      callback({
        type = "server",
        host = config.host or "127.0.0.1",
        port = config.port or 8086,
      })
    end

    dap.configurations.lua = {
      {
        type = "nlua",
        request = "attach",
        name = "Attach to Neovim",
      },
    }
  end,
}
