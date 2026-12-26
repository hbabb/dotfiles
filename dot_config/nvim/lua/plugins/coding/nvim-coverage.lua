return {
  "andythigpen/nvim-coverage",
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  opts = {
    auto_reload = true,
    summary = {
      min_coverage = 80.0,
    },
    signs = {
      covered = { text = "▎" },
      uncovered = { text = "▎" },
      partial = { text = "▎" },
    },
  },

  -- stylua: ignore
  keys = {
    { "<leader>tc", "<cmd>Coverage<cr>", desc = "Load Coverage" },
    { "<leader>tC", "<cmd>CoverageToggle<cr>", desc = "Toggle Coverage" },
    { "<leader>tv", "<cmd>CoverageSummary<cr>", desc = "Coverage Summary" },
    { "<leader>tx", "<cmd>CoverageClear<cr>", desc = "Clear Coverage" },
  },
}
