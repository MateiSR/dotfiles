vim.pack.add({
	"https://github.com/lewis6991/gitsigns.nvim",
})

require("gitsigns").setup({
	signs = {
		add = { text = "│" },
		change = { text = "│" },
		delete = { text = "_" },
		topdelete = { text = "‾" },
		changedelete = { text = "~" },
		untracked = { text = "┆" },
	},
	on_attach = function(bufnr)
		local gs = require("gitsigns")
		local function map(lhs, rhs)
			vim.keymap.set("n", lhs, rhs, { buf = bufnr })
		end

		-- In diff windows ]c and [c keep their built-in meaning.
		local function map_hunk_motion(lhs, direction)
			map(lhs, function()
				if vim.wo.diff then
					vim.cmd.normal({ lhs, bang = true })
				else
					gs.nav_hunk(direction)
				end
			end)
		end
		map_hunk_motion("]c", "next")
		map_hunk_motion("[c", "prev")

		map("<leader>hs", gs.stage_hunk)
		map("<leader>hr", gs.reset_hunk)
		map("<leader>hS", gs.stage_buffer)
		-- stage_hunk unstages when the cursor is on a staged hunk.
		map("<leader>hu", gs.stage_hunk)
		map("<leader>hR", gs.reset_buffer)
		map("<leader>hp", gs.preview_hunk)
		map("<leader>hb", function()
			gs.blame_line({ full = true })
		end)
		map("<leader>tb", gs.toggle_current_line_blame)
		map("<leader>hd", gs.diffthis)
		map("<leader>td", gs.preview_hunk_inline)
	end,
})
