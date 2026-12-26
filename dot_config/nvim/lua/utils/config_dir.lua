-- ================================================================================================
-- TITLE : config_dir
-- ABOUT : Finds this Neovim config's folder inside chezmoi's source
--         (~/.local/share/chezmoi/dot_config/nvim), so <leader>rc, <leader>fc and the dashboard's
--         "Config" open the files chezmoi tracks. Edits there take effect after `chezmoi apply`.
--         Falls back to ~/.config/nvim when chezmoi isn't installed or doesn't manage the config.
-- ================================================================================================

return function()
  return vim.fn.stdpath("config")
end
