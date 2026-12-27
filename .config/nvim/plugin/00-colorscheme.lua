local palette = vim.fn.stdpath("config") .. "/noctalia.lua"

-- Noctalia writes the palette on its first start; the built-in colours cover the time before that.
local function apply()
	vim.cmd.colorscheme(vim.uv.fs_stat(palette) and "noctalia" or "default")
end

apply()

vim.api.nvim_create_autocmd("Signal", {
	pattern = "SIGUSR1",
	nested = true,
	callback = function()
		apply()
		vim.cmd.redraw()
	end,
})
