vim.pack.add({
	"https://github.com/kdheepak/lazygit.nvim",
})

vim.keymap.set("n", "<leader>G", "<cmd>LazyGit<cr>", { desc = "Git" })
