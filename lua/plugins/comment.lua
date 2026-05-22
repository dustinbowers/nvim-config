return {
	{
		"numToStr/Comment.nvim",
		event = { "BufEnter" },
		config = function()
			---@diagnostic disable-next-line: missing-fields
			require("Comment").setup()

			local ft = require("Comment.ft")
			ft.set("reason", { "//%s", "/*%s*/" })
		end,
	},
}
