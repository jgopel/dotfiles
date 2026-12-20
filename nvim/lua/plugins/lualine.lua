local function is_focused()
  return vim.g.nvim_focused
end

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
        { "mode", cond = is_focused },
      },
      lualine_b = {
        { "branch", cond = is_focused },
        { "diff", cond = is_focused },
        { "diagnostics", cond = is_focused },
      },
      lualine_c = { { "filename", path = 1, file_status = true } },
      lualine_x = {
        {
          function()
            return require("direnv").statusline()
          end,
          cond = is_focused,
        },
        { "encoding", cond = is_focused },
        { "fileformat", cond = is_focused },
        { "filetype", cond = is_focused },
      },
      lualine_y = {
        { "progress", cond = is_focused },
      },
      lualine_z = {
        { "location", cond = is_focused },
      },
    },
    inactive_sections = {
      lualine_c = { { "filename", path = 1, file_status = true, newfile_status = true } },
    },
    extensions = { "nvim-tree" },
  },
}
