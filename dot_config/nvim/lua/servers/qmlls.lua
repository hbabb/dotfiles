return function(capabilities)
  vim.lsp.config("qmlls", {
    capabilities = capabilities,
  })
end
