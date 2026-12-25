return {
  -- Theme: Sonokai
  { "sainnhe/sonokai" },

  { "tpope/vim-abolish" },
  { "tpope/vim-repeat" },
  { "tpope/vim-surround" },
  { "tpope/vim-sleuth" },
  { "okuuva/auto-save.nvim", opts = {} },
  { "vim-scripts/Tabmerge" },

  -- Direnv integration
  {
    "NotAShelf/direnv.nvim",
    opts = {
      autoload_direnv = true,
      statusline = { enabled = true },
    },
  },

  -- File Explorer
  {
    "nvim-tree/nvim-tree.lua",
    cmd = { "NvimTreeToggle", "NvimTreeFindFile", "NvimTreeFindFileToggle" },
    keys = {
      { "<leader>e", "<cmd>NvimTreeToggle<CR>", desc = "Toggle File Explorer" },
      { "<leader>o", "<cmd>NvimTreeFindFile<CR>", desc = "Find file" },
    },
    opts = { view = { width = 40 } },
  },
}
