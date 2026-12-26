local root = require("utils.root")
local config_dir = require("utils.config_dir")

-- Open a Telescope picker
local function pick(name, opts)
  return function()
    local options = type(opts) == "function" and opts() or vim.deepcopy(opts or {})

    -- Preserve the root/cwd toggle
    if name == "find_files" or name == "live_grep" then
      local project = root()
      local cwd = vim.fn.getcwd()

      options.attach_mappings = function(_, map)
        map({ "i", "n" }, "<a-c>", function(prompt_bufnr)
          local actions = require("telescope.actions")
          local state = require("telescope.actions.state")

          options.default_text = state.get_current_line()
          actions.close(prompt_bufnr)

          options.cwd = (options.cwd or cwd) == project and cwd or project

          vim.schedule(pick(name, options))
        end)

        return true
      end
    end

    require("telescope.builtin")[name](options)
  end
end

-- Resolve the project root when the picker opens
local function project()
  return { cwd = root() }
end

-- Flash integration
local function flash(prompt_bufnr)
  require("flash").jump({
    pattern = "^",
    label = { after = { 0, 0 } },
    search = {
      mode = "search",
      exclude = {
        function(win)
          return vim.bo[vim.api.nvim_win_get_buf(win)].filetype ~= "TelescopeResults"
        end,
      },
    },
    action = function(match)
      local picker = require("telescope.actions.state").get_current_picker(prompt_bufnr)

      picker:set_selection(match.pos[1] - 1)
    end,
  })
end

-- Trouble integration
local function trouble(...)
  require("trouble.sources.telescope").open(...)
end

return {
  {
    "nvim-telescope/telescope.nvim",
    version = "*",
    cmd = "Telescope",

    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope-project.nvim",
      "nvim-telescope/telescope-github.nvim",
      "debugloop/telescope-undo.nvim",
    },

    opts = {
      defaults = {
        layout_strategy = "horizontal",
        layout_config = {
          width = 0.90,
          height = 0.85,
          preview_width = 0.55,
        },

        mappings = {
          i = {
            ["<a-t>"] = trouble,
            ["<a-s>"] = flash,
          },
          n = {
            ["<a-t>"] = trouble,
            ["<a-s>"] = flash,
            ["s"] = flash,
          },
        },
      },

      pickers = {
        find_files = {
          hidden = true,
          find_command = {
            "rg",
            "--files",
            "--color",
            "never",
            "--glob",
            "!.git",
          },
        },

        live_grep = {
          additional_args = {
            "--hidden",
            "--glob",
            "!.git",
          },
        },

        grep_string = {
          additional_args = {
            "--hidden",
            "--glob",
            "!.git",
          },
        },

        buffers = {
          sort_lastused = true,
        },

        colorscheme = {
          enable_preview = true,
        },
      },
    },

    config = function(_, opts)
      local telescope = require("telescope")

      telescope.setup(opts)
      telescope.load_extension("project")
      telescope.load_extension("gh")
      telescope.load_extension("undo")
    end,

    -- stylua: ignore
    keys = {
      -- General
      { "<leader>,", pick("buffers"), desc = "Buffers" },
      { "<leader>/", pick("live_grep", project), desc = "Grep (Root Dir)" },
      { "<leader>:", pick("command_history"), desc = "Command History" },
      { "<leader><space>", pick("find_files", project), desc = "Find Files (Root Dir)" },

      -- Find
      { "<leader>fb", pick("buffers"), desc = "Buffers" },
      { "<leader>fB", pick("buffers", { show_all_buffers = true }), desc = "Buffers (all)" },
      { "<leader>fc", pick("find_files", function() return { cwd = config_dir() } end), desc = "Find Config File" },
      { "<leader>ff", pick("find_files", project), desc = "Find Files (Root Dir)" },
      { "<leader>fF", pick("find_files"), desc = "Find Files (cwd)" },
      { "<leader>fg", pick("git_files"), desc = "Find Files (git-files)" },
      { "<leader>fr", pick("oldfiles"), desc = "Recent Files" },
      { "<leader>fR", pick("oldfiles", { cwd_only = true }), desc = "Recent (cwd)" },
      { "<leader>fp", "<cmd>Telescope project<cr>", desc = "Projects" },
      { "<leader>fh", pick("help_tags"), desc = "Help Pages" },
      { "<leader>fx", pick("diagnostics", { bufnr = 0 }), desc = "Diagnostics (file)" },
      { "<leader>fX", pick("diagnostics"), desc = "Diagnostics (project)" },

      -- Git
      { "<leader>gd", "<cmd>Gitsigns diff<cr>", desc = "Git Diff (hunks)" },
      { "<leader>gD", "<cmd>Gitsigns diff origin<cr>", desc = "Git Diff (origin)" },
      { "<leader>gs", pick("git_status"), desc = "Git Status" },
      { "<leader>gS", pick("git_stash"), desc = "Git Stash" },
      { "<leader>gl", pick("git_commits", project), desc = "Git Log" },
      { "<leader>gL", pick("git_commits"), desc = "Git Log (cwd)" },
      { "<leader>gb", pick("git_bcommits_range"), desc = "Git Blame Line" },
      { "<leader>gf", pick("git_bcommits"), desc = "Git Current File History" },

      -- GitHub
      { "<leader>gi", "<cmd>Telescope gh issues state=open<cr>", desc = "GitHub Issues (open)" },
      { "<leader>gI", "<cmd>Telescope gh issues state=all<cr>", desc = "GitHub Issues (all)" },
      { "<leader>gp", "<cmd>Telescope gh pull_request state=open<cr>", desc = "GitHub Pull Requests (open)" },
      { "<leader>gP", "<cmd>Telescope gh pull_request state=all<cr>", desc = "GitHub Pull Requests (all)" },

      -- Grep
      { "<leader>sb", pick("current_buffer_fuzzy_find"), desc = "Buffer Lines" },
      { "<leader>sB", pick("live_grep", { grep_open_files = true }), desc = "Grep Open Buffers" },
      { "<leader>sg", pick("live_grep", project), desc = "Grep (Root Dir)" },
      { "<leader>sG", pick("live_grep"), desc = "Grep (cwd)" },
      { "<leader>sp", pick("find_files", function() return { cwd = config_dir() .. "/lua/plugins" } end), desc = "Search Plugin Specs" },
      { "<leader>sw", pick("grep_string", project), mode = { "n", "x" }, desc = "Selection or Word (Root Dir)" },
      { "<leader>sW", pick("grep_string"), mode = { "n", "x" }, desc = "Selection or Word (cwd)" },

      -- Search
      { '<leader>s"', pick("registers"), desc = "Registers" },
      { "<leader>s/", pick("search_history"), desc = "Search History" },
      { "<leader>sa", pick("autocommands"), desc = "Autocmds" },
      { "<leader>sc", pick("command_history"), desc = "Command History" },
      { "<leader>sC", pick("commands"), desc = "Commands" },
      { "<leader>sd", pick("diagnostics"), desc = "Diagnostics" },
      { "<leader>sD", pick("diagnostics", { bufnr = 0 }), desc = "Buffer Diagnostics" },
      { "<leader>sh", pick("help_tags"), desc = "Help Pages" },
      { "<leader>sH", pick("highlights"), desc = "Highlights" },
      { "<leader>si", "<cmd>Nerdy list<cr>", desc = "Icons" },
      { "<leader>sj", pick("jumplist"), desc = "Jumps" },
      { "<leader>sk", pick("keymaps"), desc = "Keymaps" },
      { "<leader>sl", pick("loclist"), desc = "Location List" },
      { "<leader>sM", pick("man_pages", { sections = { "ALL" } }), desc = "Man Pages" },
      { "<leader>sm", pick("marks"), desc = "Marks" },
      { "<leader>sR", pick("resume"), desc = "Resume" },
      { "<leader>sq", pick("quickfix"), desc = "Quickfix List" },
      { "<leader>su", "<cmd>Telescope undo<cr>", desc = "Undotree" },

      -- UI
      { "<leader>uC", pick("colorscheme"), desc = "Colorschemes" },
    },
  },

  -- Nerd Font icon picker
  {
    "2KAbhishek/nerdy.nvim",
    cmd = "Nerdy",
    opts = {
      picker = "telescope",
    },
  },
}
