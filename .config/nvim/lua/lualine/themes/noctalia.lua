local c = dofile(vim.fn.stdpath("config") .. "/noctalia.lua")

local function mode(color)
	return {
		a = { fg = color, bg = c.bg, gui = "bold" },
		b = { fg = c.soft, bg = c.bg },
		c = { fg = c.muted, bg = c.bg },
	}
end

return {
	normal = mode(c.fg),
	insert = mode(c.green),
	visual = mode(c.magenta),
	replace = mode(c.red),
	command = mode(c.yellow),
	inactive = mode(c.faint),
}
