-- lua/plugins/dashboard.lua

return {
	"goolord/alpha-nvim",
	event = "VimEnter",
	config = function()
		local alpha = require("alpha")
		local dashboard = require("alpha.themes.dashboard")
		local config = {
			layout = {},
			opts = {
				nx = 100,
			},
		}
		local header = {
			type = "text",
			val = {
				"            ▄▄▄▄ ",
				"           ▀▄██▄▀      ▄ ",
				"    █       ▄██▄       ▀   ▄ ",
				"▄▀▀██ ▄▄▄█▄ █▄▄█ █▄▄▄█ █▀█▀▄ ",
				"▀██▀█ ▄█▄██ ▄██▄ █▄█▄█ █████ ",
				" ▄▄█▀ █▀▀ █ █▀▀█ █ ▀ █ ▀▄▄▄▀ ",
			},
			opts = {
				hl = "Type",
				position = "center",
			},
		}

		local buttons = {
			type = "group",
			val = {
				dashboard.button("n", "  Новый файл", ":ene <BAR> startinsert <CR>"),
				dashboard.button("f", "  Найти файл", ":Telescope find_files <CR>"),
				dashboard.button("r", "  Недавние файлы", ":Telescope oldfiles <CR>"),
				dashboard.button("b", "  Избранное", function()
					local harpoon = require("harpoon")
					harpoon.ui:toggle_quick_menu(harpoon:list())
				end),
				--	dashboard.button("c", "  Конфигурация", ":e $MYVIMRC <CR>"),
			},
			opts = {
				--	spacing = 1,
			},
		}
		vim.api.nvim_set_hl(0, "MyFooter", {
			fg = "#666666",
			bold = true,
		})
		local my_ascii_footer = {
			"",
			"spc n .......................Файловый менеджер",
			"spc b .......................Избранное",
			"spc z .......................Замена в файле",
			"spc ff ......................Найти файлы",
			"spc fg ......................Поиск по содержимому",
			"",
			"           ▀██▀█  █  █ ▄█▄ █ █ █ █ ███ ",
			"            █  █ ▄█ ▄█ █ █ ▄ █ █ █ █ ███ ",
		}

		local footer = {
			type = "text",
			val = my_ascii_footer,
			opts = {
				hl = "MyFooter",
				position = "center",
			},
		}

		config.layout = {
			{ type = "padding", val = 5 },
			header,
			{ type = "padding", val = 2 },
			buttons,
			{ type = "padding", val = 0 },
			footer,
		}

		alpha.setup(config)
	end,
	dependencies = { "nvim-tree/nvim-web-devicons" },
}
