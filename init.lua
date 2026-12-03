
-- =========================================================
-- Neovim configuration - Rust development
-- Requires Neovim 0.12+ (vim.pack.add)
-- =========================================================

-- LEADER
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- =========================================================
-- OPTIONS
-- =========================================================

local o = vim.opt

o.number = true
o.relativenumber = true
o.mouse = "a"
o.clipboard = "unnamedplus"
o.ignorecase = true
o.smartcase = true
o.hlsearch = true
o.incsearch = true
o.undofile = true
o.scrolloff = 8
o.sidescrolloff = 8
o.signcolumn = "yes"
o.termguicolors = true
o.cursorline = true
o.splitright = true
o.splitbelow = true
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.softtabstop = 4
o.smartindent = true
o.updatetime = 250
o.timeoutlen = 400
o.completeopt = { "menu", "menuone", "noselect" }

-- =========================================================
-- PLUGINS
-- =========================================================

vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/echasnovski/mini.nvim",
})

-- Mini modules
require("mini.pick").setup()
require("mini.files").setup()
require("mini.comment").setup()

-- =========================================================
-- GENERAL KEYMAPS
-- =========================================================

local map = vim.keymap.set

-- Save / quit
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit" })
map("n", "<leader>Q", "<cmd>qa<cr>", { desc = "Quit all" })

-- File navigation
map("n", "<leader>f", "<cmd>Pick files<cr>", {
  desc = "Find files",
})

map("n", "<leader>/", "<cmd>Pick grep_live<cr>", {
  desc = "Live grep",
})

map("n", "<leader>e", function()
  MiniFiles.open()
end, {
  desc = "File explorer",
})

-- Buffer navigation
map("n", "<leader>bn", "<cmd>bnext<cr>", {
  desc = "Next buffer",
})

map("n", "<leader>bp", "<cmd>bprevious<cr>", {
  desc = "Previous buffer",
})

map("n", "<leader>bd", "<cmd>bdelete<cr>", {
  desc = "Delete buffer",
})

-- Search
map("n", "<Esc>", "<cmd>nohlsearch<cr>", {
  desc = "Clear search highlighting",
})

-- Better movement
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

-- Move selected lines
map("v", "J", ":m '>+1<CR>gv=gv")
map("v", "K", ":m '<-2<CR>gv=gv")

-- Window navigation
map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")

-- =========================================================
-- TERMINAL
-- =========================================================

-- Leave terminal mode with Escape
map("t", "<Esc>", "<C-\\><C-n>", {
  desc = "Exit terminal mode",
})

-- Open terminal
map("n", "<leader>tt", "<cmd>botright split | terminal<cr>", {
  desc = "Open terminal",
})

-- =========================================================
-- LSP CONFIGURATION
-- =========================================================

-- Lua language server
vim.lsp.enable("lua_ls")

-- Rust Analyzer
vim.lsp.config("rust_analyzer", {
  settings = {
    ["rust-analyzer"] = {
      check = {
        command = "clippy",
      },

      cargo = {
        allFeatures = true,
        targetDir = true,
      },

      procMacro = {
        enable = true,
      },

      inlayHints = {
        typeHints = {
          enable = true,
        },

        parameterHints = {
          enable = true,
        },

        chainingHints = {
          enable = true,
        },
      },
    },
  },
})

vim.lsp.enable("rust_analyzer")

-- =========================================================
-- LSP ATTACH
-- =========================================================

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)

    local function lspmap(keys, fn, desc)
      map("n", keys, fn, {
        buffer = ev.buf,
        desc = desc,
      })
    end

    -- Navigation
    lspmap("gd", vim.lsp.buf.definition, "Go to definition")
    lspmap("gD", vim.lsp.buf.declaration, "Go to declaration")
    lspmap("gr", vim.lsp.buf.references, "Find references")
    lspmap("gi", vim.lsp.buf.implementation, "Go to implementation")
    lspmap("K", vim.lsp.buf.hover, "Hover documentation")

    -- Refactoring
    lspmap("<leader>r", vim.lsp.buf.rename, "Rename symbol")
    lspmap("<leader>ca", vim.lsp.buf.code_action, "Code action")
    lspmap("<leader>ds", vim.lsp.buf.document_symbol, "Document symbols")

    -- Diagnostics
    lspmap("<leader>d", vim.diagnostic.open_float, "Show diagnostic")
    lspmap("[d", vim.diagnostic.goto_prev, "Previous diagnostic")
    lspmap("]d", vim.diagnostic.goto_next, "Next diagnostic")

    -- Inlay hints
    if client and client.name == "rust_analyzer" then
      vim.lsp.inlay_hint.enable(true, {
        bufnr = ev.buf,
      })
    end

    -- Native LSP completion
    vim.lsp.completion.enable(
      true,
      ev.data.client_id,
      ev.buf,
      {
        autotrigger = true,
      }
    )
  end,
})

-- =========================================================
-- DIAGNOSTICS
-- =========================================================

vim.diagnostic.config({
  virtual_text = {
    spacing = 4,
    prefix = "●",
  },

  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,

  float = {
    border = "rounded",
    source = "if_many",
  },
})

-- =========================================================
-- FORMAT ON SAVE
-- =========================================================

vim.api.nvim_create_autocmd("BufWritePre", {
  pattern = "*.rs",

  callback = function(ev)
    vim.lsp.buf.format({
      bufnr = ev.buf,
      async = false,
      timeout_ms = 3000,

      filter = function(client)
        return client.name == "rust_analyzer"
      end,
    })
  end,
})

-- =========================================================
-- CARGO WORKFLOW
-- =========================================================

vim.api.nvim_create_autocmd("FileType", {
  pattern = "rust",

  callback = function()
    vim.cmd.compiler("cargo")
  end,
})

-- Run Cargo commands in an integrated terminal
local function cargo_terminal(command)
  vim.cmd("botright 12split")
  vim.cmd("terminal cargo " .. command)
  vim.cmd("startinsert")
end

map("n", "<leader>rr", function()
  cargo_terminal("run")
end, {
  desc = "Cargo run",
})

map("n", "<leader>rt", function()
  cargo_terminal("test")
end, {
  desc = "Cargo test",
})

map("n", "<leader>rc", function()
  cargo_terminal("check")
end, {
  desc = "Cargo check",
})

map("n", "<leader>rl", function()
  cargo_terminal("clippy")
end, {
  desc = "Cargo clippy",
})

-- Build and populate quickfix
map("n", "<leader>rb", function()
  vim.cmd("make")
  vim.cmd("copen")
end, {
  desc = "Cargo build (quickfix)",
})

-- =========================================================
-- QUICKFIX
-- =========================================================

map("n", "<leader>co", "<cmd>copen<cr>", {
  desc = "Open quickfix",
})

map("n", "<leader>cc", "<cmd>cclose<cr>", {
  desc = "Close quickfix",
})

map("n", "<leader>cn", "<cmd>cnext<cr>", {
  desc = "Next quickfix item",
})

map("n", "<leader>cp", "<cmd>cprev<cr>", {
  desc = "Previous quickfix item",
})

-- =========================================================
-- AUTOCOMMANDS
-- =========================================================

-- Highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    vim.highlight.on_yank()
  end,
})

-- Remove trailing whitespace on save
vim.api.nvim_create_autocmd("BufWritePre", {
  callback = function()
    local view = vim.fn.winsaveview()
    vim.cmd([[%s/\s\+$//e]])
    vim.fn.winrestview(view)
  end,
})

-- =========================================================
-- END
-- =========================================================
