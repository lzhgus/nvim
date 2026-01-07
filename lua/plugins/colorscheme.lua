return {
  {
    "folke/tokyonight.nvim",
    lazy = false,      -- 立刻加载
    priority = 1000,   -- 确保最先加载
    config = function()
      vim.cmd("colorscheme tokyonight")
    end,
  },
}
