-- ================================================================================================
-- TITLE : nvim-dap-ui
-- ABOUT : Debugger windows (variables, breakpoints, call stack, console). Opens when a debug
--         session starts and closes when it ends.
-- LINKS :
--   > github : https://github.com/rcarriga/nvim-dap-ui
-- ================================================================================================

return {
  "rcarriga/nvim-dap-ui",
  lazy = false,
  dependencies = {
    "nvim-dap",
    "nvim-neotest/nvim-nio",
  },

  keys = {
    {
      "<leader>du",
      function()
        require("dapui").toggle()
      end,
      desc = "Debug UI",
    },
    {
      "<leader>de",
      function()
        require("dapui").eval()
      end,
      desc = "Evaluate Expression",
      mode = { "n", "x" },
    },
  },

  config = function()
    local dap = require("dap")
    local dapui = require("dapui")

    dapui.setup()

    dap.listeners.before.attach.dapui_config = function()
      dapui.open()
    end

    dap.listeners.before.launch.dapui_config = function()
      dapui.open()
    end

    dap.listeners.before.event_terminated.dapui_config = function()
      dapui.close()
    end

    dap.listeners.before.event_exited.dapui_config = function()
      dapui.close()
    end
  end,
}
