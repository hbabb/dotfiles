-- ================================================================================================
-- TITLE : nvim-dap
-- ABOUT : Debugger keymaps (LazyVim's dap/core extra).
--         Go's debugger is in debug/nvim-dap-go.lua, Python's in debug/nvim-dap-python.lua,
--         Rust's comes from rustaceanvim. The dap-ui open/close setup is in debug/nvim-dap-ui.lua.
-- LINKS :
--   > github : https://github.com/mfussenegger/nvim-dap
-- ================================================================================================

---@param config {type?:string, args?:string[]|fun():string[]?}
local function get_args(config)
  --[[@as string[] | string ]]
  local args = type(config.args) == "function" and (config.args() or {}) or config.args or {}
  local args_str = type(args) == "table" and table.concat(args, " ") or args --[[@as string]]

  config = vim.deepcopy(config)
  ---@cast args string[]
  config.args = function()
    local new_args = vim.fn.expand(vim.fn.input("Run with args: ", args_str)) --[[@as string]]
    return require("dap.utils").splitstr(new_args)
  end
  return config
end

return {
  url = "https://codeberg.org/mfussenegger/nvim-dap.git",
  name = "nvim-dap",

  dependencies = {
    -- shows variable values next to the code while debugging
    { "theHamsta/nvim-dap-virtual-text", opts = {} },
  },

  config = function()
    local dap = require("dap")

    -- JavaScript / TypeScript debugger
    for _, adapter in ipairs({ "pwa-node", "pwa-chrome" }) do
      dap.adapters[adapter] = {
        type = "server",
        host = "127.0.0.1",
        port = "${port}",
        executable = {
          command = "js-debug-adapter",
          args = { "${port}" },
        },
      }
    end

    -- JavaScript / TypeScript / frontend frameworks
    for _, language in ipairs({
      "javascript",
      "javascriptreact",
      "typescript",
      "typescriptreact",
      "vue",
      "svelte",
    }) do
      dap.configurations[language] = {
        {
          name = "Launch Node.js File",
          type = "pwa-node",
          request = "launch",
          program = "${file}",
          cwd = "${workspaceFolder}",
          sourceMaps = true,
        },
        {
          name = "Attach to Node.js",
          type = "pwa-node",
          request = "attach",
          port = 9229,
          cwd = "${workspaceFolder}",
          sourceMaps = true,
        },
        {
          name = "Debug Web Application",
          type = "pwa-chrome",
          request = "launch",
          runtimeExecutable = vim.fn.exepath("brave-origin"),
          url = function()
            return vim.fn.input("Application URL:", "http://localhost:5173")
          end,
          webRoot = "${workspaceFolder}",
          sourceMaps = true,
          userDataDir = true,
        },
      }
    end

    -- C / C++ debugger
    dap.adapters.codelldb = {
      type = "server",
      host = "127.0.0.1",
      port = "${port}",
      executable = {
        command = "codelldb",
        args = { "--port", "${port}" },
      },
    }

    dap.configurations.cpp = {
      {
        name = "Launch Executable",
        type = "codelldb",
        request = "launch",
        program = function()
          return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
        end,
        cwd = "${workspaceFolder}",
        stopOnEntry = false,
      },
      {
        name = "Attach to Process",
        type = "codelldb",
        request = "attach",
        pid = require("dap.utils").pick_process,
      },
    }

    dap.configurations.c = vim.deepcopy(dap.configurations.cpp)
  end,

  -- stylua: ignore
  keys = {
    {
      "<leader>dB",
      function() require("dap").set_breakpoint(vim.fn.input('Breakpoint condition: '))
      end, desc = "Breakpoint Condition" },
    { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle Breakpoint" },
    { "<leader>dc", function() require("dap").continue() end, desc = "Run/Continue" },
    { "<leader>da", function() require("dap").continue({ before = get_args }) end, desc = "Run with Args" },
    { "<leader>dC", function() require("dap").run_to_cursor() end, desc = "Run to Cursor" },
    { "<leader>dg", function() require("dap").goto_() end, desc = "Go to Line (No Execute)" },
    { "<leader>di", function() require("dap").step_into() end, desc = "Step Into" },
    { "<leader>dj", function() require("dap").down() end, desc = "Down" },
    { "<leader>dk", function() require("dap").up() end, desc = "Up" },
    { "<leader>dl", function() require("dap").run_last() end, desc = "Run Last" },
    { "<leader>do", function() require("dap").step_out() end, desc = "Step Out" },
    { "<leader>dO", function() require("dap").step_over() end, desc = "Step Over" },
    { "<leader>dP", function() require("dap").pause() end, desc = "Pause" },
    { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
    { "<leader>ds", function() require("dap").session() end, desc = "Session" },
    { "<leader>dt", function() require("dap").terminate() end, desc = "Terminate" },
    { "<leader>dw", function() require("dap.ui.widgets").hover() end, desc = "Widgets" },
  },
}
