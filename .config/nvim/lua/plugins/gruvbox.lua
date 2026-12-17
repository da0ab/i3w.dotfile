return {
  {
    "ellisonleao/gruvbox.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      palette_overrides = {
        dark0 = "#1e1e2e", -- Заменяет стандартный темный фон на ваш (цвета Catppuccin Mocha)
      },
      overrides = {
        LineNr = { bg = "#1e1e2e" }, -- Фон номеров строк
        SignColumn = { bg = "#1e1e2e" }, -- Фон колонки значков (слева от цифр)
        CursorLineNr = { bg = "#1e1e2e" }, -- Фон номера текущей строки (если включен cursorline)
      },
    },
    config = function(_, opts)
      require("gruvbox").setup(opts)
      vim.cmd([[colorscheme gruvbox]])
    end,
  },
}



