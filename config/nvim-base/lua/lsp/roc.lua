-- Roc language server (built into the compiler: `roc experimental-lsp`)
if vim.fn.executable("roc") == 0 then
	return
end

vim.lsp.config("roc", {
	cmd = { "roc", "experimental-lsp" },
	filetypes = { "roc" },
	root_markers = { "main.roc", ".git" },
	capabilities = require("cmp_nvim_lsp").default_capabilities(),
})

vim.lsp.enable("roc")
