return {
  {
    "sindrets/diffview.nvim",
    keys = {
      { "<leader>dvo", "<cmd>DiffviewOpen<CR>", desc = "Open Diff View" },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require("gitsigns").setup({
        on_attach = function(bufnr)
          local gs = package.loaded.gitsigns
          local function map(mode, l, r, opts)
            opts = opts or {}
            opts.buffer = bufnr
            vim.keymap.set(mode, l, r, opts)
          end
          map("n", "<leader>hs", gs.stage_hunk, { desc = "Stage Git Hunk" })
          map("v", "<leader>hs", function()
            gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
          end, { desc = "Stage Selected Git Lines" })
          map("n", "]h", function()
            if vim.wo.diff then
              return "]c"
            end
            vim.schedule(gs.next_hunk)
            return "<Ignore>"
          end, { expr = true, desc = "Next Git Hunk" })
          map("n", "[h", function()
            if vim.wo.diff then
              return "[c"
            end
            vim.schedule(gs.prev_hunk)
            return "<Ignore>"
          end, { expr = true, desc = "Previous Git Hunk" })
        end,
      })
    end,
  },
  { "akinsho/git-conflict.nvim", config = true },
}
