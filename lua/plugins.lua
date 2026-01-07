-- ~/.config/nvim/lua/plugins.lua
return {
  { "nvim-lua/plenary.nvim" },

  -- Fuzzy search
  { "ibhagwan/fzf-lua", dependencies = { "nvim-lua/plenary.nvim" } },

  -- Mason: installs language servers
  { "williamboman/mason.nvim" },
  { "williamboman/mason-lspconfig.nvim" },

  -- Nice diagnostics UI (optional but light)
  { "folke/trouble.nvim", dependencies = { "nvim-tree/nvim-web-devicons" } },
  { "nvim-tree/nvim-web-devicons" },
}

