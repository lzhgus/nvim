
-- Make <leader> = space (common and comfy)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- ===== basic (your 10 lines, lua version) =====
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.clipboard = "unnamedplus"
vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.cmd("syntax on")
vim.cmd("filetype plugin indent on")

-- ===== lazy.nvim bootstrap =====
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins")

-- ===== fzf-lua keymaps (fuzzy search) =====
local fzf = require("fzf-lua")

-- Find files (fuzzy)
vim.keymap.set("n", "<leader>ff", fzf.files, { desc = "Find files" })

-- Search text in project (ripgrep + fuzzy)
vim.keymap.set("n", "<leader>fg", fzf.live_grep, { desc = "Live grep" })

-- Buffers
vim.keymap.set("n", "<leader>fb", fzf.buffers, { desc = "Buffers" })

-- Help tags
vim.keymap.set("n", "<leader>fh", fzf.help_tags, { desc = "Help" })

-- ===== LSP (Neovim 0.11+ native config) =====
require("mason").setup()
require("mason-lspconfig").setup({
  ensure_installed = { "ts_ls", "pyright", "omnisharp" },
})

-- Keymaps for LSP (only active after a server attaches)
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local opts = { buffer = args.buf }
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
    vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
    vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
    vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)
    vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts)

    vim.keymap.set("n", "<leader>xx", function()
  	require("trouble").toggle()
    end, { desc = "Diagnostics (Trouble)" })

    vim.keymap.set("n", "<leader>fs", function()
  	require("fzf-lua").lsp_document_symbols()
    end, { desc = "Document symbols" })
  end,
})

-- Wire up servers (mason installs binaries; this tells nvim how to launch them)
vim.lsp.config("ts_ls", {})
vim.lsp.config("pyright", {})
vim.lsp.config("omnisharp", {})

vim.lsp.enable({ "ts_ls", "pyright", "omnisharp" })

-- ===== Auto start LSP by filetype (Neovim 0.11+) =====

-- ---- Helper: find C# project root ----
local function cs_root(bufnr)
  local file = vim.api.nvim_buf_get_name(bufnr)
  if file == "" then
    return nil
  end

  local dir = vim.fs.dirname(file)

  -- 1) Look for *.sln
  local sln = vim.fs.find(function(name)
    return name:match("%.sln$")
  end, { path = dir, upward = true })[1]

  if sln then
    return vim.fs.dirname(sln)
  end

  -- 2) Look for *.csproj
  local csproj = vim.fs.find(function(name)
    return name:match("%.csproj$")
  end, { path = dir, upward = true })[1]

  if csproj then
    return vim.fs.dirname(csproj)
  end

  -- 3) Fallback to git root
  return vim.fs.root(bufnr, { ".git" })
end

-- ---- FileType-based LSP startup ----
vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    local ft = vim.bo[args.buf].filetype

    -- TypeScript / JavaScript
    if ft == "typescript"
      or ft == "typescriptreact"
      or ft == "javascript"
      or ft == "javascriptreact" then

      vim.lsp.start({
        name = "ts_ls",
        cmd = { "typescript-language-server", "--stdio" },
        root_dir = vim.fs.root(args.buf, {
          "package.json",
          "tsconfig.json",
          ".git",
        }),
      })

    -- Python
    elseif ft == "python" then
      vim.lsp.start({
        name = "pyright",
        cmd = { "pyright-langserver", "--stdio" },
        root_dir = vim.fs.root(args.buf, {
          "pyproject.toml",
          "requirements.txt",
          ".git",
        }),
      })

    -- C#
    elseif ft == "cs" then
      local root = cs_root(args.buf)
      if not root then return end

      vim.lsp.start({
	name = "omnisharp",
	cmd = {
	  vim.fn.stdpath("data") .. "/mason/bin/omnisharp",
	  "--languageserver",
	  "--stdio",
	},
	root_dir = root,
      })
    end
  end,
})
