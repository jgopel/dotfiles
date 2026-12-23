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
      local function stage_hunk_range(gs, range)
        local fn = gs.stage_hunk
        for i = 1, 10 do
          local name, val = debug.getupvalue(fn, i)
          if not name then
            break
          end
          if name == "fn" and type(val) == "function" then
            return val(range)
          end
        end
        return fn(range)
      end

      local function stage_operator(mode)
        if mode == nil then
          vim.o.operatorfunc = stage_operator
          return "g@"
        end

        local lnum_from, col_from = vim.fn.line("'["), vim.fn.col("'[")
        local lnum_to, col_to = vim.fn.line("']"), vim.fn.col("']")
        if (lnum_from > lnum_to) or (lnum_from == lnum_to and col_from > col_to) then
          return
        end

        -- Unwrap gitsigns' mk_repeatable wrapper so `normal! g@l` inside it
        -- does not clobber dot-repeat for this g@ operator.
        stage_hunk_range(package.loaded.gitsigns, { lnum_from, lnum_to })
      end

      require("gitsigns").setup({
        on_attach = function(bufnr)
          local gs = package.loaded.gitsigns
          local function map(mode, l, r, opts)
            opts = opts or {}
            opts.buffer = bufnr
            vim.keymap.set(mode, l, r, opts)
          end
          map({ "n", "x" }, "gh", function()
            return stage_operator()
          end, { expr = true, desc = "Toggle Stage Git Changes" })
          map("n", "ghh", function()
            return stage_operator() .. "_"
          end, { expr = true, desc = "Toggle Stage Git Line" })
          map("n", "ghgh", gs.stage_hunk, { desc = "Toggle Stage Git Hunk" })
          map("o", "gh", gs.select_hunk, { desc = "Git Hunk Textobject" })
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
