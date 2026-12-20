return {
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
}
