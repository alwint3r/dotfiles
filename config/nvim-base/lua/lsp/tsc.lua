-- TypeScript 7 includes its own language server.
local config = {
	capabilities = require("cmp_nvim_lsp").default_capabilities(),
}

-- Older nvim-lspconfig releases only provide project detection under ts_ls.
if not vim.lsp.config.tsc then
	config.cmd = { "tsc", "--lsp", "--stdio" }
	config.filetypes = vim.lsp.config.ts_ls.filetypes
	config.root_dir = vim.lsp.config.ts_ls.root_dir
end

vim.lsp.config("tsc", config)
vim.lsp.enable("tsc")
