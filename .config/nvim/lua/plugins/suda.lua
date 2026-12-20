return {
  {
    "LongYinStudio/suda.nvim",
    event = { "BufReadPre", "BufNewFile" },
    cmd = { "SudaWrite", "SudaRead", "SudaEdit", "SudoWrite", "SudoRead", "SudoEdit" },
    opts = {},
    keys = {
      { "<leader>w", "<cmd>SudaWrite<CR>", desc = "Sudo Write" },
    },
  },
}
