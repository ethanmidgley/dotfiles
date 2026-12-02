return {
  {
    "ethanmidgley/magic-case.nvim",
    config = function()
      local magic_case = require("magic-case")
      vim.keymap.set("i", "<C-g>m", magic_case.start, { desc = "Start magic case" })
    end,
  },

  {
    "m4xshen/hardtime.nvim",
    lazy = false,
    dependencies = { "MunifTanjim/nui.nvim" },
    opts = {},
  },

  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    ---@module "ibl"
    ---@type ibl.config
    opts = {
      indent = {
        char = "│",
      },
      scope = {
        enabled = true,
      },
      exclude = {
        filetypes = { "dashboard" },
      },
    },
    config = function(_, opts)
      local ibl = require("ibl")

      ibl.setup(opts)
    end,
  },

  {
    "johnfrankmorgan/whitespace.nvim",
    opts = {
      -- `highlight` configures which highlight is used to display
      -- trailing whitespace
      highlight = "NvimInternalError",

      -- `ignored_filetypes` configures which filetypes to ignore when
      -- displaying trailing whitespace
      ignored_filetypes = { "TelescopePrompt", "Trouble", "help", "dashboard", "neo-tree-popup", "gitcommit" },

      -- `ignore_terminal` configures whether to ignore terminal buffers
      ignore_terminal = true,

      -- `return_cursor` configures if cursor should return to previous
      -- position after trimming whitespace
      return_cursor = true,
    },
    config = function(_, opts)
      local whitespaces_nvim = require("whitespace-nvim")
      whitespaces_nvim.setup(opts)

      vim.keymap.set("n", "<Leader>t", whitespaces_nvim.trim, { desc = "Trim trailing whitespace" })
    end,
  },

  {
    "lewis6991/gitsigns.nvim",
    opts = {
      signs_staged_enable = true,
      signcolumn = true, -- Toggle with `:Gitsigns toggle_signs`
      numhl = true, -- Toggle with `:Gitsigns toggle_numhl`
      linehl = false, -- Toggle with `:Gitsigns toggle_linehl`
      word_diff = false, -- Toggle with `:Gitsigns toggle_word_diff`
      watch_gitdir = {
        follow_files = true,
      },
      auto_attach = true,
      attach_to_untracked = false,
      current_line_blame_formatter = "<author>, <author_time:%R> - <summary>",
      blame_formatter = nil, -- Use default
      sign_priority = 6,
      update_debounce = 100,
      status_formatter = nil, -- Use default
      max_file_length = 40000, -- Disable if file is longer than this (in lines)
    },
    config = function(_, opts)
      local gitsigns = require("gitsigns")

      opts.on_attach = function(bufnr)
        vim.keymap.set("n", "<Leader>gb", function()
          gitsigns.blame_line({ full = true })
        end, { desc = "Show git blame for current line", buffer = bufnr })
      end

      gitsigns.setup(opts)
    end,
  },

  {
    "arnamak/stay-centered.nvim",
    lazy = false,
    opts = {
      -- The filetype is determined by the vim filetype, not the file extension. In order to get the filetype, open a file and run the command:
      -- :lua print(vim.bo.filetype)
      skip_filetypes = { "dashboard" },
      -- Set to false to disable by default
      enabled = true,
      -- allows scrolling to move the cursor without centering, default recommended
      allow_scroll_move = true,
      -- temporarily disables plugin on left-mouse down, allows natural mouse selection
      -- try disabling if plugin causes lag, function uses vim.on_key
      disable_on_mouse = true,
    },
    config = function(_, opts)
      local stay_centered = require("stay-centered")
      stay_centered.setup(opts)

      vim.keymap.set({ "n", "v" }, "<Leader>tw", stay_centered.toggle, { desc = "Toggle stay-centered.nvim" })
    end,
  },

  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      -- your configuration comes here
      -- or leave it empty to use the default settings
      -- refer to the configuration section below
    },
  },

  {
    "folke/ts-comments.nvim",
    opts = {},
    event = "VeryLazy",
    enabled = vim.fn.has("nvim-0.10.0") == 1,
  },

  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    opts = {
      filesystem = {
        filtered_items = {
          hide_dotfiles = false,
        },
      },
    },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons", -- not strictly required, but recommended
      "MunifTanjim/nui.nvim",
      -- "3rd/image.nvim", -- Optional image support in preview window: See `# Preview Mode` for more information
    },
  },

  {
    "nvim-telescope/telescope.nvim",
    branch = "master",
    version = false,
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      local telescope = require("telescope")
      local actions = require("telescope.actions")

      telescope.setup({
        pickers = {
          find_files = {
            hidden = true,
            find_command = {
              "fd",
              "--type",
              "f",
              "--hidden",
              "--exclude",
              "node_modules",
              "--exclude",
              ".git",
            },
          },
          live_grep = {
            additional_args = function()
              return {
                "--hidden",
              }
            end,
          },
        },
        defaults = {
          file_ignore_patterns = {
            "%.git/",
          },
          mappings = {
            i = {
              ["<C-k>"] = actions.move_selection_previous,
              ["<C-j>"] = actions.move_selection_next,
              ["<C-q>"] = actions.send_selected_to_qflist + actions.open_qflist,
            },
          },
        },
      })

      telescope.load_extension("fzf")
    end,
  },

  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      { "L3MON4D3/LuaSnip", name = vim.g.is_nix and "luasnip" or nil },
      "saadparwaiz1/cmp_luasnip",
      "rafamadriz/friendly-snippets",
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")

      require("luasnip.loaders.from_vscode").lazy_load()

      cmp.setup({
        auto_brackets = {},
        completion = {
          completeopt = "menu,menuone,preview,noselect",
        },
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-k>"] = cmp.mapping.select_prev_item(),
          ["<C-j>"] = cmp.mapping.select_next_item(),
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<C-e>"] = cmp.mapping.abort(),
          ["<Return>"] = cmp.mapping.confirm({ select = false }),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "buffer" },
          { name = "path" },
        }),
      })
    end,
  },

  -- formatting with conform
  {
    "stevearc/conform.nvim",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local conform = require("conform")

      conform.setup({
        formatters_by_ft = {
          javascript = { "prettier" },
          typescript = { "prettier" },
          javascriptreact = { "prettier" },
          typescriptreact = { "prettier" },
          svelte = { "prettier" },
          css = { "prettier" },
          html = { "prettier" },
          json = { "prettier" },
          yaml = { "prettier" },
          markdown = { "prettier" },
          graphql = { "prettier" },
          lua = { "stylua" },
          python = { "isort", "black" },
        },
        format_on_save = {
          lsp_fallback = true,
          async = false,
          timeout_ms = 5000,
        },
      })
      vim.keymap.set({ "n", "v" }, "<leader>mp", function()
        conform.format({
          lsp_fallback = true,
          async = false,
          timeout_ms = 500,
        })
      end, { desc = "Format file or range (in visual mode)" })
    end,
  },

  -- linting with nvim-lint
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local lint = require("lint")

      lint.linters_by_ft = {
        javascript = { "eslint_d" },
        typescript = { "eslint_d" },
        javascriptreact = { "eslint_d" },
        typescriptreact = { "eslint_d" },
        svelte = { "eslint_d" },
        python = { "pylint" },
      }

      local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

      vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
        group = lint_augroup,
        callback = function()
          lint.try_lint()
        end,
      })

      vim.keymap.set("n", "<leader>l", function()
        lint.try_lint()
      end, { desc = "Trigger linting for current file" })

      local VENV = os.getenv("VIRTUAL_ENV")
      if VENV then
        local bin_path = VENV .. "/bin/"
        local pylint = lint.linters["pylint"]

        if pylint then
          pylint.cmd = bin_path .. pylint.cmd
        end
      end
    end,
  },

  {
    "chrishrb/gx.nvim",
    keys = { { "gx", "<cmd>Browse<cr>", mode = { "n", "x" } } },
    cmd = { "Browse" },
    init = function()
      vim.g.netrw_nogx = 1 -- disable netrw gx
    end,
    dependencies = { "nvim-lua/plenary.nvim" }, -- Required for Neovim < 0.10.0
    config = true, -- default settings
    submodules = false, -- not needed, submodules are required only for tests
  },

  {
    "lervag/vimtex",
    lazy = false,
    init = function()
      vim.g.vimtex_view_method = "skim"
      vim.g.vimtex_view_reverse_method = 1
      vim.g.vimtex_compiler_latexmk = { aux_dir = "aux" }
      vim.g.vimtex_quickfix_mode = 0
    end,
  },
}
