return {
	"nvim-lualine/lualine.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	config = function()
		require("lualine").setup({
			options = {
				theme = "auto",
			},
			sections = {
				lualine_a = { "mode" },
				lualine_b = {},
				lualine_c = {
					{
						"filename",
						path = 2,
					},
				},
				lualine_x = {
					"encoding",
				},
				lualine_y = {},
				lualine_z = {
					function()
						return tostring(vim.fn.col("."))
					end,
				},
			},
		})
	end,
}
