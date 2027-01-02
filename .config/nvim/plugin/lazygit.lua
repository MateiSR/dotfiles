vim.pack.add({
	"https://github.com/kdheepak/lazygit.nvim",
})

vim.g.lazygit_floating_window_border_chars = "single"

vim.keymap.set("n", "<leader>gg", "<cmd>LazyGit<cr>", { desc = "Git" })
