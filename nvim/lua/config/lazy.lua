--==============================================================================
-- Bootstrap lazy.nvim
--==============================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
-- Home Manager makes ~/.config/nvim read-only; keep lazy.nvim's generated
-- lockfile in XDG state (~/.local/state/nvim/lazy-lock.json) so :Lazy update
-- can write to it.
local lazy_lockfile = vim.fn.stdpath("state") .. "/lazy-lock.json"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

--==============================================================================
-- Plugins with lazy.nvim
--==============================================================================
require("lazy").setup({
  -- Theme: Sonokai
  { "sainnhe/sonokai" },

  {
    "alexghergh/nvim-tmux-navigation",
    config = function()
      require("nvim-tmux-navigation").setup({})

      local tmux_dirs = { h = "L", j = "D", k = "U", l = "R" }
      local tmux_edge_flags = {
        h = "pane_at_left",
        j = "pane_at_bottom",
        k = "pane_at_top",
        l = "pane_at_right",
      }

      local function navigate_no_wrap(direction)
        local winnr = vim.fn.winnr()
        pcall(vim.cmd, "wincmd " .. direction)
        if winnr ~= vim.fn.winnr() then
          return
        end
        if not vim.env.TMUX then
          return
        end
        local socket = vim.fn.split(vim.env.TMUX, ",")[1]
        local at_edge =
          vim.fn.system("tmux -S " .. socket .. " display-message -p '#{" .. tmux_edge_flags[direction] .. "}'")
        if vim.trim(at_edge) ~= "1" then
          vim.fn.system("tmux -S " .. socket .. " select-pane -" .. tmux_dirs[direction])
        end
      end

      vim.keymap.set("n", "<M-h>", function()
        navigate_no_wrap("h")
      end, { silent = true })
      vim.keymap.set("n", "<M-j>", function()
        navigate_no_wrap("j")
      end, { silent = true })
      vim.keymap.set("n", "<M-k>", function()
        navigate_no_wrap("k")
      end, { silent = true })
      vim.keymap.set("n", "<M-l>", function()
        navigate_no_wrap("l")
      end, { silent = true })
    end,
  },

  { "tpope/vim-abolish" },
  { "tpope/vim-surround" },
  { "tpope/vim-sleuth" },
  { "pocco81/auto-save.nvim" },
  { "vim-scripts/Tabmerge" },
  { "numToStr/Comment.nvim" },

  -- AI
  {
    "milanglacier/minuet-ai.nvim",
    enabled = vim.env.OPENROUTER_API_KEY ~= nil and vim.env.OPENROUTER_API_KEY ~= "",
    event = "InsertEnter",
    cmd = "Minuet",
    dependencies = { "nvim-lua/plenary.nvim", "saghen/blink.cmp" },
    config = function()
      local minuet = require("minuet")
      minuet.setup({
        provider = "openai_compatible",
        request_timeout = 2.5,
        throttle = 1500,
        debounce = 600,
        provider_options = {
          openai_compatible = {
            model = "deepseek/deepseek-v4-flash",
            api_key = "OPENROUTER_API_KEY",
            end_point = "https://openrouter.ai/api/v1/chat/completions",
            name = "Openrouter",
            stream = true,
            optional = {
              max_tokens = 56,
              top_p = 0.9,
              provider = { sort = "throughput" },
              reasoning_effort = "none",
            },
          },
        },
        virtualtext = {
          keymap = {
            accept = "<M-A>",
            accept_line = "<M-a>",
            accept_n_lines = "<M-z>",
            prev = "<M-[>",
            next = "<M-]>",
            dismiss = "<M-e>",
          },
        },
      })
      local blink = require("blink.cmp")
      blink.add_source_provider("minuet", {
        name = "Minuet",
        module = "minuet.blink",
        async = true,
        timeout_ms = minuet.config.request_timeout * 1000,
      })
      for _, ft in ipairs({ "c", "cpp", "lua", "nix", "python", "rust", "sh" }) do
        blink.add_filetype_source(ft, "minuet")
      end
    end,
  },

  -- Git Integration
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
  { "akinsho/git-conflict.nvim", version = "*", config = true },

  -- File Explorer
  {
    "nvim-tree/nvim-tree.lua",
    cmd = { "NvimTreeToggle", "NvimTreeFindFileToggle" },
    keys = {
      { "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle File Explorer" } },
      { "<leader>o", "<cmd>NvimTreeFindFile<CR>", { desc = "Find file" } },
    },
    opts = { view = { width = 40 } },
  },

  -- Status Line
  {
    "nvim-lualine/lualine.nvim",
    config = function(_, opts)
      vim.g.nvim_focused = true
      require("lualine").setup(opts)

      vim.api.nvim_create_autocmd("FocusLost", {
        callback = function()
          vim.g.nvim_focused = false
          require("lualine").refresh()
        end,
      })
      vim.api.nvim_create_autocmd("FocusGained", {
        callback = function()
          vim.g.nvim_focused = true
          require("lualine").refresh()
        end,
      })
    end,
    opts = {
      sections = {
        lualine_a = {
          {
            "mode",
            cond = function()
              return vim.g.nvim_focused
            end,
          },
        },
        lualine_b = {
          {
            "branch",
            cond = function()
              return vim.g.nvim_focused
            end,
          },
          {
            "diff",
            cond = function()
              return vim.g.nvim_focused
            end,
          },
          {
            "diagnostics",
            cond = function()
              return vim.g.nvim_focused
            end,
          },
        },
        lualine_c = { { "filename", path = 1, file_status = true } },
        lualine_x = {
          {
            function()
              return require("direnv").statusline()
            end,
            cond = function()
              return vim.g.nvim_focused
            end,
          },
          {
            "encoding",
            cond = function()
              return vim.g.nvim_focused
            end,
          },
          {
            "fileformat",
            cond = function()
              return vim.g.nvim_focused
            end,
          },
          {
            "filetype",
            cond = function()
              return vim.g.nvim_focused
            end,
          },
        },
        lualine_y = {
          {
            "progress",
            cond = function()
              return vim.g.nvim_focused
            end,
          },
        },
        lualine_z = {
          {
            "location",
            cond = function()
              return vim.g.nvim_focused
            end,
          },
        },
      },
      inactive_sections = {
        lualine_c = { { "filename", path = 1, file_status = true, newfile_status = true } },
      },
      extensions = { "nvim-tree" },
    },
  },

  -- Direnv integration
  {
    "NotAShelf/direnv.nvim",
    opts = {
      autoload_direnv = true,
      statusline = { enabled = true },
    },
  },

  -- Syntax Highlighting
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        "c",
        "cpp",
        "rust",
        "python",
        "lua",
        "vim",
        "vimdoc",
        "query",
        "markdown",
        "json",
        "yaml",
        "toml",
        "bash",
        "nix",
      })
    end,
  },
  { "nvim-treesitter/nvim-treesitter-context" },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    lazy = false,
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
      })

      local select = require("nvim-treesitter-textobjects.select")
      local swap = require("nvim-treesitter-textobjects.swap")

      vim.keymap.set({ "x", "o" }, "aa", function()
        select.select_textobject("@parameter.outer", "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "ia", function()
        select.select_textobject("@parameter.inner", "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "af", function()
        select.select_textobject("@function.outer", vim.bo.filetype == "rust" and "functions" or "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "if", function()
        select.select_textobject("@function.inner", "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "ac", function()
        select.select_textobject("@class.outer", "textobjects")
      end)
      vim.keymap.set({ "x", "o" }, "ic", function()
        select.select_textobject("@class.inner", "textobjects")
      end)
      vim.keymap.set("n", "<leader>a", function()
        swap.swap_next("@parameter.inner")
      end)
      vim.keymap.set("n", "<leader>A", function()
        swap.swap_previous("@parameter.inner")
      end)
    end,
  },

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

  -- Language server plugins
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "saghen/blink.cmp" },
    config = function()
      vim.lsp.config("lua_ls", {
        settings = { Lua = { diagnostics = { globals = { "vim" } } } },
      })
      vim.lsp.config("rust_analyzer", {
        settings = {
          ["rust-analyzer"] = {
            cargo = {
              allFeatures = true,
              allTargets = true,
              targetDir = true,
            },
            inlayHints = {
              bindingModeHints = { enable = false },
              chainingHints = { enable = true },
              closingBraceHints = { enable = true, minLines = 25 },
              closureReturnTypeHints = { enable = "with_block" },
              lifetimeElisionHints = { enable = "always", useParameterNames = false },
              maxLength = 25,
              parameterHints = { enable = true },
              reborrowHints = { enable = "always" },
              renderColons = true,
              typeHints = {
                enable = true,
                hideClosureInitialization = false,
                hideNamedConstructor = false,
              },
            },
          },
        },
      })
      vim.lsp.enable({ "clangd", "lua_ls", "rust_analyzer", "ruff", "ty" })
      if vim.fn.executable("pyright-langserver") == 1 then
        vim.lsp.enable("pyright")
      end

      local on_attach_common = function(client, bufnr)
        local bufopts = { noremap = true, silent = true, buffer = bufnr }
        vim.keymap.set("n", "gD", vim.lsp.buf.declaration, bufopts)
        vim.keymap.set("n", "<leader>vgD", function()
          vim.cmd("vsplit")
          vim.lsp.buf.declaration()
        end, bufopts)
        vim.keymap.set("n", "<leader>xgD", function()
          vim.cmd("split")
          vim.lsp.buf.declaration()
        end, bufopts)
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, bufopts)
        vim.keymap.set("n", "<leader>vgd", function()
          vim.cmd("vsplit")
          vim.lsp.buf.definition()
        end, bufopts)
        vim.keymap.set("n", "<leader>xgd", function()
          vim.cmd("split")
          vim.lsp.buf.definition()
        end, bufopts)
        vim.keymap.set("n", "K", vim.lsp.buf.hover, bufopts)
        vim.keymap.set("n", "gi", vim.lsp.buf.implementation, bufopts)
        vim.keymap.set("n", "<leader>ld", vim.lsp.buf.type_definition, bufopts)
        vim.keymap.set("n", "<leader>lr", vim.lsp.buf.rename, bufopts)
        vim.keymap.set({ "n", "v" }, "<leader>la", vim.lsp.buf.code_action, bufopts)
        vim.keymap.set("n", "gr", vim.lsp.buf.references, bufopts)

        if client.server_capabilities.inlayHintProvider then
          vim.keymap.set("n", "<leader>it", function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
          end, { desc = "Toggle Inlay Hints", buffer = bufnr })
        end

        vim.diagnostic.config({
          virtual_text = true,
          signs = true,
          underline = true,
          update_in_insert = false,
          severity_sort = true,
        })
      end

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          on_attach_common(client, ev.buf)
        end,
      })

      vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, { desc = "Go to previous diagnostic" })
      vim.keymap.set("n", "]d", vim.diagnostic.goto_next, { desc = "Go to next diagnostic" })
      vim.keymap.set("n", "<leader>dl", vim.diagnostic.open_float, { desc = "Open diagnostics float" })
      vim.keymap.set("n", "<leader>dq", vim.diagnostic.setloclist, { desc = "Open diagnostics quickfix list" })
    end,
  },

  -- Formatting: conform.nvim
  {
    "stevearc/conform.nvim",
    cmd = "ConformInfo",
    init = function()
      vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
    end,
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_fallback = true })
        end,
        desc = "Formatting buffer with conform",
      },
    },
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        python = { "isort", "ruff_format" },
        rust = { "rustfmt" },
        c = { "clang_format" },
        cpp = { "clang_format" },
        bash = { "beautysh" },
        markdown = { "mdformat" },
        json = { "prettier" },
        yaml = { "prettier" },
        toml = { "prettier" },
      },
      formatters = {
        mdformat = {
          -- mdformat discovers config from cwd when reading stdin.
          cwd = function(_, ctx)
            return ctx.dirname
          end,
          append_args = function(_, ctx)
            local config = vim.fs.find(".mdformat.toml", { path = ctx.dirname, upward = true, type = "file" })[1]
            -- CLI options override config, so only supply a fallback when none exists.
            return config and {} or { "--wrap=80" }
          end,
        },
      },
    },
  },

  -- Linting: nvim-lint
  {
    "mfussenegger/nvim-lint",
    event = { "BufWritePost", "BufReadPost", "InsertLeave" },
    keys = {
      {
        "<leader>cl",
        function()
          require("lint").try_lint()
        end,
        desc = "Trigger linting",
      },
    },
    config = function()
      -- Skip linters whose command is missing, such as on hosts without dev tools.
      local function available(linters)
        return vim.tbl_filter(function(name)
          local linter = require("lint").linters[name]
          return vim.fn.executable(linter and linter.cmd or name) == 1
        end, linters)
      end

      local lint_augroup = vim.api.nvim_create_augroup("nvim-lint-autogroup", { clear = true })
      require("lint").linters_by_ft = {
        bash = available({ "shellcheck" }),
        c = available({ "clangtidy" }),
        cpp = available({ "clangtidy" }),
        python = available({ "pylint", "flake8", "mypy", "pyright" }),
        rust = available({ "clippy" }),
      }
      vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave", "TextChanged" }, {
        group = lint_augroup,
        callback = function(args)
          require("lint").try_lint(nil, { bufnr = args.buf })
        end,
      })
    end,
  },

  -- Autocompletion: Blink
  {
    "saghen/blink.cmp",
    version = "*",
    lazy = false,
    dependencies = { "L3MON4D3/LuaSnip" },
    config = function()
      require("luasnip.loaders.from_vscode").lazy_load()
      local keymap = {
        preset = "default",
        ["<C-j>"] = { "select_next", "fallback" },
        ["<C-k>"] = { "select_prev", "fallback" },
        ["<CR>"] = { "select_and_accept", "fallback" },
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      }
      local cmdline_keymap = { preset = "cmdline" }
      for i = 1, 10 do
        local key = "<M-" .. i % 10 .. ">"
        local function accept(cmp)
          if cmp.is_menu_visible() and cmp.get_items()[i] then
            return cmp.accept({ index = i })
          end
        end
        keymap[key] = { accept, "fallback" }
        cmdline_keymap[key] = keymap[key]
      end

      require("blink.cmp").setup({
        keymap = keymap,
        cmdline = { keymap = cmdline_keymap, completion = { menu = { auto_show = true } } },
        fuzzy = { implementation = "prefer_rust_with_warning", sorts = { "exact", "score", "sort_text" } },
        snippets = { preset = "luasnip" },
        signature = { enabled = true },
        sources = {
          providers = {
            lsp = vim.tbl_extend("force", { fallbacks = {} }, require("config.rust-completion")),
            path = { fallbacks = {} },
            buffer = { min_keyword_length = 3 },
          },
        },
        completion = {
          keyword = { range = "full" },
          documentation = { auto_show = true },
          ghost_text = { enabled = true },
          list = { selection = { auto_insert = true } },
          menu = {
            draw = {
              treesitter = { "lsp" },
              columns = {
                { "item_idx" },
                { "kind_icon" },
                { "label", "label_description", gap = 1 },
                { "source_name" },
              },
              components = {
                item_idx = {
                  text = function(ctx)
                    return ctx.idx <= 10 and tostring(ctx.idx % 10) or " "
                  end,
                  highlight = "Comment",
                },
              },
            },
          },
        },
      })
    end,
  },
}, {
  lockfile = lazy_lockfile,
})
