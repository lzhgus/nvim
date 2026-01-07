-- lua/plugins/copilot.lua
return {
  {
    "github/copilot.vim",
    lazy = false,
    config = function()
      -- optional: disable default tab mapping
      vim.g.copilot_no_tab_map = true
    end,
  }
}
