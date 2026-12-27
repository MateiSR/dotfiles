vim.pack.add({
	"https://github.com/nvim-lualine/lualine.nvim",
	"https://github.com/nvim-tree/nvim-web-devicons",
})

local function mode()
	local register = vim.fn.reg_recording()
	if register ~= "" then
		return "Recording @" .. register
	end
	return vim.api.nvim_get_mode().mode:upper()
end

require("lualine").setup({
	options = {
		section_separators = "",
		component_separators = "",
	},
	sections = {
		lualine_a = { mode },
		lualine_b = { "branch" },
		lualine_c = { "filename" },
		lualine_x = { "encoding", "fileformat", "filetype" },
		lualine_y = { "progress" },
		lualine_z = { "location" },
	},
})
