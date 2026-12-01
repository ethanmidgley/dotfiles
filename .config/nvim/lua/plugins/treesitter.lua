return {

  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      if not vim.g.is_nix then
        require("nvim-treesitter").install({
          "tsx",
          "html",
          "javascript",
          "typescript",
          "cmake",
          "cpp",
          "css",
          "lua",
          "gitignore",
          "go",
          "graphql",
          "http",
          "php",
          "prisma",
          "scss",
          "sql",
          "svelte",
          "python",
          "haskell",
          "elixir",
          "eex",
          "heex",
          "vue",
          "yaml",
        })
      end

      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          if not pcall(vim.treesitter.start, args.buf) then
            return
          end
          vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end,
      })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    lazy = false,
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    init = function()
      vim.g.no_plugin_maps = true
    end,
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
        move = { set_jumps = true },
      })

      local select = require("nvim-treesitter-textobjects.select")
      local move = require("nvim-treesitter-textobjects.move")
      local swap = require("nvim-treesitter-textobjects.swap")
      local repeat_move = require("nvim-treesitter-textobjects.repeatable_move")

      local selects = {
        ["a="] = { "@assignment.outer", "Select outer part of an assignment" },
        ["i="] = { "@assignment.inner", "Select inner part of an assignment" },
        ["l="] = { "@assignment.lhs", "Select left hand side of an assignment" },
        ["r="] = { "@assignment.rhs", "Select right hand side of an assignment" },

        ["aa"] = { "@parameter.outer", "Select outer part of a parameter/argument" },
        ["ia"] = { "@parameter.inner", "Select inner part of a parameter/argument" },

        ["ai"] = { "@conditional.outer", "Select outer part of a conditional" },
        ["ii"] = { "@conditional.inner", "Select inner part of a conditional" },

        ["al"] = { "@loop.outer", "Select outer part of a loop" },
        ["il"] = { "@loop.inner", "Select inner part of a loop" },

        ["af"] = { "@call.outer", "Select outer part of a function call" },
        ["if"] = { "@call.inner", "Select inner part of a function call" },

        ["am"] = { "@function.outer", "Select outer part of a method/function definition" },
        ["im"] = { "@function.inner", "Select inner part of a method/function definition" },

        ["ac"] = { "@class.outer", "Select outer part of a class" },
        ["ic"] = { "@class.inner", "Select inner part of a class" },
      }
      for lhs, spec in pairs(selects) do
        vim.keymap.set({ "x", "o" }, lhs, function()
          select.select_textobject(spec[1], "textobjects")
        end, { desc = spec[2] })
      end

      local swaps = {
        ["<leader>na"] = { "swap_next", "@parameter.inner", "Swap parameter/argument with next" },
        ["<leader>nm"] = { "swap_next", "@function.outer", "Swap function with next" },
        ["<leader>pa"] = { "swap_previous", "@parameter.inner", "Swap parameter/argument with previous" },
        ["<leader>pm"] = { "swap_previous", "@function.outer", "Swap function with previous" },
      }
      for lhs, spec in pairs(swaps) do
        vim.keymap.set("n", lhs, function()
          swap[spec[1]](spec[2])
        end, { desc = spec[3] })
      end

      local moves = {
        -- next start
        ["]f"] = { "goto_next_start", "@call.outer", "textobjects", "Next function call start" },
        ["]m"] = { "goto_next_start", "@function.outer", "textobjects", "Next method/function def start" },
        ["]c"] = { "goto_next_start", "@class.outer", "textobjects", "Next class start" },
        ["]i"] = { "goto_next_start", "@conditional.outer", "textobjects", "Next conditional start" },
        ["]l"] = { "goto_next_start", "@loop.outer", "textobjects", "Next loop start" },
        -- the old `@scope` capture is `@local.scope` in the locals query group
        ["]s"] = { "goto_next_start", "@local.scope", "locals", "Next scope" },
        ["]z"] = { "goto_next_start", "@fold", "folds", "Next fold" },

        -- next end
        ["]F"] = { "goto_next_end", "@call.outer", "textobjects", "Next function call end" },
        ["]M"] = { "goto_next_end", "@function.outer", "textobjects", "Next method/function def end" },
        ["]C"] = { "goto_next_end", "@class.outer", "textobjects", "Next class end" },
        ["]I"] = { "goto_next_end", "@conditional.outer", "textobjects", "Next conditional end" },
        ["]L"] = { "goto_next_end", "@loop.outer", "textobjects", "Next loop end" },

        -- previous start
        ["[f"] = { "goto_previous_start", "@call.outer", "textobjects", "Prev function call start" },
        ["[m"] = { "goto_previous_start", "@function.outer", "textobjects", "Prev method/function def start" },
        ["[c"] = { "goto_previous_start", "@class.outer", "textobjects", "Prev class start" },
        ["[i"] = { "goto_previous_start", "@conditional.outer", "textobjects", "Prev conditional start" },
        ["[l"] = { "goto_previous_start", "@loop.outer", "textobjects", "Prev loop start" },

        -- previous end
        ["[F"] = { "goto_previous_end", "@call.outer", "textobjects", "Prev function call end" },
        ["[M"] = { "goto_previous_end", "@function.outer", "textobjects", "Prev method/function def end" },
        ["[C"] = { "goto_previous_end", "@class.outer", "textobjects", "Prev class end" },
        ["[I"] = { "goto_previous_end", "@conditional.outer", "textobjects", "Prev conditional end" },
        ["[L"] = { "goto_previous_end", "@loop.outer", "textobjects", "Prev loop end" },
      }
      for lhs, spec in pairs(moves) do
        vim.keymap.set({ "n", "x", "o" }, lhs, function()
          move[spec[1]](spec[2], spec[3])
        end, { desc = spec[4] })
      end

      -- vim way: ; goes to the direction you were moving.
      vim.keymap.set({ "n", "x", "o" }, ";", repeat_move.repeat_last_move)
      vim.keymap.set({ "n", "x", "o" }, ",", repeat_move.repeat_last_move_opposite)

      -- Optionally, make builtin f, F, t, T also repeatable with ; and ,
      vim.keymap.set({ "n", "x", "o" }, "f", repeat_move.builtin_f_expr, { expr = true })
      vim.keymap.set({ "n", "x", "o" }, "F", repeat_move.builtin_F_expr, { expr = true })
      vim.keymap.set({ "n", "x", "o" }, "t", repeat_move.builtin_t_expr, { expr = true })
      vim.keymap.set({ "n", "x", "o" }, "T", repeat_move.builtin_T_expr, { expr = true })
    end,
  },
}
