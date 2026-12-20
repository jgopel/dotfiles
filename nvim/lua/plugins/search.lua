return {
  -- Find and Replace
  {
    "MagicDuck/grug-far.nvim",
    keys = {
      {
        "<leader>fr",
        function()
          require("grug-far").open({ transient = true })
        end,
        desc = "Find & Replace",
      },
      {
        "<leader>fw",
        function()
          require("grug-far").open({ transient = true, prefills = { search = vim.fn.expand("<cword>") } })
        end,
        desc = "Find & Replace (word under cursor)",
      },
      {
        "<leader>fr",
        function()
          require("grug-far").open({
            transient = true,
            prefills = { search = require("grug-far").get_current_visual_selection() },
          })
        end,
        mode = "x",
        desc = "Find & Replace (selection)",
      },
    },
    opts = {
      engines = {
        ripgrep = {
          extraArgs = table.concat(require("config.rg-flags"), " "),
        },
      },
    },
  },

  -- Fuzzy Finder: Telescope
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = "Telescope",
    keys = {
      {
        "<leader>ff",
        function()
          local rg_flags = require("config.rg-flags")
          require("telescope.builtin").find_files({
            find_command = vim.list_extend({ "rg", "--files" }, rg_flags),
          })
        end,
        desc = "Find files (ignore build dirs)",
      },
      {
        "<leader>fv",
        function()
          require("telescope.builtin").find_files({ find_command = { "rg", "--files", "--hidden", "--no-ignore" } })
        end,
        desc = "Find files (verbose)",
      },
      {
        "<leader>ft",
        function()
          require("telescope.builtin").treesitter()
        end,
        desc = "Search treesitter",
      },
      {
        "<leader>fg",
        function()
          local rg_flags = require("config.rg-flags")
          require("telescope.builtin").live_grep({ additional_args = rg_flags })
        end,
        desc = "Live grep",
      },
    },
  },
}
