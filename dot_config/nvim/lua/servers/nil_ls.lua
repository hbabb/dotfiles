return function(capabilities)
  vim.lsp.config("nil_ls", {
    capabilities = capabilities,
    settings = {
      ["nil"] = {
        formatting = {
          command = { "nixfmt" },
        },
      },
    },
  })
end
