vim.diagnostic.config({
	virtual_text = {
		prefix = "●",
		source = true,
	},
	severity_sort = true,
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = " ",
			[vim.diagnostic.severity.WARN] = " ",
			[vim.diagnostic.severity.HINT] = "",
			[vim.diagnostic.severity.INFO] = " ",
		},
	},
	float = {
		border = "rounded",
		source = true,
	},
})
