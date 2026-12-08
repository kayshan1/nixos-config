-- Leader Keys
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Core Options
local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.mouse = "a"
opt.clipboard = "unnamedplus"
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.smartindent = true
opt.wrap = false
opt.ignorecase = true
opt.smartcase = true
opt.termguicolors = true
opt.signcolumn = "yes"
opt.updatetime = 250
opt.scrolloff = 8
opt.splitright = true
opt.splitbelow = true
opt.undofile = true

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Plugin Suite
require("lazy").setup({
  -- Fallback Theme (Used before Noctalia generates its palette)
  { "catppuccin/nvim", name = "catppuccin", priority = 1000 },

  -- Icons & UI
  { "nvim-tree/nvim-web-devicons", lazy = true },
  {
    "nvim-lualine/lualine.nvim",
    opts = {
      options = {
        theme = "auto",
        component_separators = "|",
        section_separators = { left = "", right = "" },
      },
    },
  },
  { "akinsho/bufferline.nvim", version = "*", opts = {} },
  { "folke/which-key.nvim", event = "VeryLazy", opts = {} },
  { "lukas-reineke/indent-blankline.nvim", main = "ibl", opts = {} },
  { "folke/todo-comments.nvim", dependencies = { "nvim-lua/plenary.nvim" }, opts = {} },

  -- File Explorer (Neo-tree)
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = { "nvim-lua/plenary.nvim", "MunifTanjim/nui.nvim" },
    keys = { { "<leader>e", "<cmd>Neotree toggle<cr>", desc = "Toggle Explorer" } },
    opts = { filesystem = { filtered_items = { hide_dotfiles = false } } },
  },

  -- Fuzzy Finder (Telescope)
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find Files" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Live Grep" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
      { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Help Tags" },
    },
  },

  -- Syntax Highlighting (Treesitter)
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = {
          "php", "typescript", "tsx", "javascript", "html", "css",
          "json", "nix", "lua", "bash", "sql", "markdown",
        },
        highlight = { enable = true },
        indent = { enable = true },
      })
    end,
  },

  -- LSP Configuration
  {
    "neovim/nvim-lspconfig",
    config = function()
      local servers = {
        "intelephense", "ts_ls", "html", "cssls",
        "jsonls", "tailwindcss", "nil_ls", "lua_ls", "bashls",
      }
      for _, lsp in ipairs(servers) do
        vim.lsp.enable(lsp)
      end
    end,
  },

  -- Autocompletion (blink.cmp)
  {
    "saghen/blink.cmp",
    version = "*",
    opts = {
      keymap = { preset = "default" },
      sources = { default = { "lsp", "path", "buffer" } },
    },
  },

  -- Auto-Formatting (Conform)
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        nix = { "alejandra" },
        php = { "php_cs_fixer" },
        javascript = { "prettierd" },
        typescript = { "prettierd" },
        typescriptreact = { "prettierd" },
        json = { "prettierd" },
        css = { "prettierd" },
      },
      format_on_save = { timeout_ms = 500, lsp_fallback = true },
    },
  },

  -- Debugging Suite (nvim-dap + UI for PHP & React/TS)
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "theHamsta/nvim-dap-virtual-text",
    },
    keys = {
      { "<F5>", function() require("dap").continue() end, desc = "Debug: Start/Continue" },
      { "<F10>", function() require("dap").step_over() end, desc = "Debug: Step Over" },
      { "<F11>", function() require("dap").step_into() end, desc = "Debug: Step Into" },
      { "<F12>", function() require("dap").step_out() end, desc = "Debug: Step Out" },
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Debug: Toggle Breakpoint" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "Debug: Toggle UI" },
      { "<leader>dt", function() require("dap").terminate() end, desc = "Debug: Terminate" },
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")
      dapui.setup()
      require("nvim-dap-virtual-text").setup()

      dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
      dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
      dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end

      -- PHP Xdebug Adapter (Listen on port 9003 for NEXZY backend)
      local ok_nix, nix_paths = pcall(require, "nix-paths")
      dap.adapters.php = {
        type = "executable",
        command = "node",
        args = {
          ok_nix and nix_paths.php_debug_adapter
            or (vim.fn.stdpath("data") .. "/vscode-php-debug/out/phpDebug.js"),
        },
      }
      dap.configurations.php = {
        {
          type = "php",
          request = "launch",
          name = "Listen for PHP Xdebug (Port 9003)",
          port = 9003,
        },
      }

      -- JavaScript / TypeScript (pwa-node)
      dap.adapters["pwa-node"] = {
        type = "server",
        host = "localhost",
        port = "${port}",
        executable = {
          command = "js-debug-adapter",
          args = { "${port}" },
        },
      }
      for _, lang in ipairs({ "typescript", "javascript", "typescriptreact", "javascriptreact" }) do
        dap.configurations[lang] = {
          {
            type = "pwa-node",
            request = "launch",
            name = "Launch Current JS/TS File",
            program = "${file}",
            cwd = "${workspaceFolder}",
          },
          {
            type = "pwa-node",
            request = "attach",
            name = "Attach to Node Process",
            processId = require("dap.utils").pick_process,
            cwd = "${workspaceFolder}",
          },
        }
      end
    end,
  },

  -- Git Integration & Floating Terminal
  { "lewis6991/gitsigns.nvim", opts = {} },
  { "numToStr/Comment.nvim", opts = {} },
  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    keys = { { "<C-\\>", "<cmd>ToggleTerm direction=float<cr>", desc = "Floating Terminal" } },
    opts = { direction = "float", float_opts = { border = "curved" } },
  },

  -- Local AI Assistant wired to Ollama (nexzy-qwen35 on RTX 3060 Ti)
  {
    "olimorris/codecompanion.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter" },
    keys = {
      { "<leader>aa", "<cmd>CodeCompanionChat Toggle<cr>", desc = "AI Chat (Ollama)" },
      { "<leader>ai", "<cmd>CodeCompanion<cr>", mode = { "n", "v" }, desc = "AI Inline Edit" },
    },
    opts = {
      adapters = {
        ollama = function()
          return require("codecompanion.adapters").extend("ollama", {
            schema = {
              model = { default = "nexzy-qwen35" },
              num_ctx = { default = 16384 },
            },
          })
        end,
      },
      strategies = {
        chat = { adapter = "ollama" },
        inline = { adapter = "ollama" },
      },
    },
  },
})

-- Core Keybindings
local map = vim.keymap.set
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save File" })
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit" })
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next Buffer" })
map("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "LSP Code Action" })
map("n", "gd", vim.lsp.buf.definition, { desc = "Go to Definition" })
map("n", "K", vim.lsp.buf.hover, { desc = "Hover Docs" })

-- Dual-Path Noctalia Theme Loader (Supports both colors/noctalia.lua & lua/noctalia.lua)
local function apply_noctalia_theme()
  if pcall(vim.cmd.colorscheme, "noctalia") then
    return
  end
  package.loaded["noctalia"] = nil
  local ok, mod = pcall(require, "noctalia")
  if ok and type(mod) == "table" and type(mod.setup) == "function" then
    mod.setup()
    return
  end
  pcall(vim.cmd.colorscheme, "catppuccin")
end
apply_noctalia_theme()

-- Live File Watcher across both ~/.config/nvim/colors and ~/.config/nvim/lua
local function watch_theme_dir(dir)
  local w = vim.uv.new_fs_event()
  if w then
    w:start(dir, {}, vim.schedule_wrap(function(_, filename)
      if filename and filename:match("noctalia") then
        apply_noctalia_theme()
      end
    end))
  end
end
watch_theme_dir(vim.fn.stdpath("config") .. "/colors")
watch_theme_dir(vim.fn.stdpath("config") .. "/lua")
