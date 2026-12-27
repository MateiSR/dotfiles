vim.pack.add({
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/mason-org/mason-lspconfig.nvim",
	"https://github.com/neovim/nvim-lspconfig",
})

local servers = {
	"lua_ls",
	"ts_ls",
	"clangd",
	"pyright",
	"rust_analyzer",
	"biome",
	"html",
	"bashls",
	"texlab",
}

require("mason").setup()
require("mason-lspconfig").setup({ ensure_installed = servers })

vim.lsp.config("pyright", {
	settings = {
		python = {
			pythonPath = vim.fn.exepath("python"),
		},
	},
})
vim.lsp.enable(servers)

vim.keymap.set("n", "gd", vim.lsp.buf.definition)
vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action)

vim.api.nvim_create_autocmd("CursorHold", {
	callback = function()
		vim.diagnostic.open_float({
			focusable = false,
			close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
			prefix = " ",
			scope = "cursor",
		})
	end,
})
