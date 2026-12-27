vim.pack.add({
	"https://github.com/nvim-tree/nvim-web-devicons",
	"https://github.com/akinsho/bufferline.nvim",
	"https://github.com/nvim-mini/mini.nvim",
})

require("mini.bufremove").setup()

require("bufferline").setup({
	options = {
		numbers = "ordinal",
		diagnostics = "nvim_lsp",
		indicator = { style = "underline" },
		close_command = function(n)
			require("mini.bufremove").delete(n, false)
		end,
		name_formatter = function(buf)
			return vim.fn.pathshorten(vim.fn.fnamemodify(buf.path, ":."))
		end,
		max_name_length = 50,
		truncate_names = false,
		offsets = {
			{ filetype = "neo-tree", text = "File Explorer", highlight = "Directory", text_align = "left" },
		},
		show_close_icon = false,
		show_buffer_close_icons = false,
	},
	highlights = {
		fill = { bg = { attribute = "bg", highlight = "Normal" } },
	},
})

local opts = { noremap = true, silent = true }
vim.keymap.set("n", "<A-c>", function()
	require("mini.bufremove").delete(0, false)
end, opts)
vim.keymap.set("n", "<S-Tab>", "<Cmd>BufferLineCyclePrev<CR>", opts)
vim.keymap.set("n", "<Tab>", "<Cmd>BufferLineCycleNext<CR>", opts)
for i = 1, 9 do
	vim.keymap.set("n", "<A-" .. i .. ">", "<Cmd>BufferLineGoToBuffer " .. i .. "<CR>", opts)
end
vim.keymap.set("n", "<A-0>", "<Cmd>BufferLineGoToBuffer -1<CR>", opts)
