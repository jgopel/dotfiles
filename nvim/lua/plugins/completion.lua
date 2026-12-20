return {
  -- Autocompletion: Blink
  {
    "saghen/blink.cmp",
    -- Stay on tagged 1.x releases for prebuilt Rust fuzzy binaries and to avoid v2 breaking changes on main.
    version = "1.*",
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
}
