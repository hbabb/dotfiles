-- ================================================================================================
-- TITLE : nvim-treesitter
-- ABOUT : Treesitter configurations and abstraction layer for Neovim.
-- NOTES : this has been updated for the latest treesitter api using branch "main"
-- LINKS :
--   > github : https://github.com/nvim-treesitter/nvim-treesitter
-- ================================================================================================

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  build = ":TSUpdate",
  lazy = false,
  config = function()
    local treesitter = require("nvim-treesitter")
    treesitter.setup({})

    local ensure_installed = {
      -- Go
      "go",
      "gomod",
      "gosum",
      "gowork",
      "templ",
      -- Python
      "python",
      "htmldjango",
      "jinja",
      -- TypeScript / JavaScript / web
      "javascript",
      "typescript",
      "tsx",
      "html",
      "css",
      "svelte",
      "vue",
      -- Ruby, C / C++, Rust
      "ruby",
      "c",
      "cpp",
      "rust",
      -- Shells
      "bash",
      "fish",
      "nu",
      "zsh",
      -- Data / config
      "sql",
      "json",
      "yaml",
      "toml",
      "nix",
      "dockerfile",
      -- Neovim config and notes
      "lua",
      "markdown",
      "markdown_inline",
      -- HTTP / API
      "hurl",
      -- QML / Qt
      "qmljs",
    }

    local parsers = treesitter.get_installed("parsers")
    local queries = treesitter.get_installed("queries")
    local missing = {}

    for _, lang in ipairs(ensure_installed) do
      if not vim.tbl_contains(parsers, lang) or not vim.tbl_contains(queries, lang) then
        table.insert(missing, lang)
      end
    end

    if #missing > 0 then
      treesitter.install(missing, { force = true }):wait(300000)
    end

    local group = vim.api.nvim_create_augroup("TreeSitterConfig", { clear = true })

    vim.api.nvim_create_autocmd("FileType", {
      group = group,
      callback = function(args)
        if
          vim.list_contains(
            treesitter.get_installed("parsers"),
            vim.treesitter.language.get_lang(args.match)
          )
        then
          vim.treesitter.start(args.buf)

          if args.match == "nix" then
            vim.bo[args.buf].smartindent = false
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end
      end,
    })
  end,
}
