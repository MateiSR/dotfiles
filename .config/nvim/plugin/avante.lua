vim.pack.add({
	"https://github.com/nvim-lua/plenary.nvim",
	"https://github.com/MunifTanjim/nui.nvim",
	"https://github.com/ColinKennedy/mega.logging",
	"https://github.com/ColinKennedy/mega.cmdparse",
	"https://github.com/nvim-tree/nvim-web-devicons",
	"https://github.com/stevearc/dressing.nvim",
	"https://github.com/MeanderingProgrammer/render-markdown.nvim",
	"https://github.com/avante-corp/avante.nvim",
})

require("dressing").setup({ input = { border = "single" } })
require("avante").setup({ provider = "copilot" })
