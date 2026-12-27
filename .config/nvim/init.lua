vim.loader.enable()

require("options")
require("diagnostics")
require("mappings")

-- Build steps some plugins need; registered here because it must exist before the first vim.pack.add().
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == "avante.nvim" and kind ~= "delete" then
			local version = dofile(ev.data.path .. "/lua/avante/version.lua")
			vim.system({ "bash", "build.sh", version }, { cwd = ev.data.path }):wait()
		elseif name == "nvim-treesitter" and kind == "update" then
			if not ev.data.active then
				vim.cmd.packadd(name)
			end
			vim.cmd.TSUpdate()
		end
	end,
})
