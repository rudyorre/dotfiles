-- Neo-tree is a Neovim plugin to browse the file system
-- https://github.com/nvim-neo-tree/neo-tree.nvim

vim.pack.add {
  { src = 'https://github.com/nvim-neo-tree/neo-tree.nvim', version = vim.version.range '*' },
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/MunifTanjim/nui.nvim',
}

vim.keymap.set('n', '\\', '<Cmd>Neotree reveal<CR>', { desc = 'NeoTree reveal', silent = true })
vim.keymap.set('n', '<leader>e', '<Cmd>Neotree toggle<CR>', { desc = 'Toggle file [E]xplorer', silent = true })

require('neo-tree').setup {
  window = {
    position = 'right',
    width = 32,
  },
  filesystem = {
    follow_current_file = { enabled = true },
    hijack_netrw_behavior = 'open_default',
    filtered_items = {
      hide_dotfiles = false,
      hide_gitignored = false,
    },
    window = {
      position = 'right',
      width = 32,
      mappings = {
        ['\\'] = 'close_window',
      },
    },
  },
}
