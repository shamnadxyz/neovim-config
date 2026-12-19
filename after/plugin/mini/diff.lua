local diff = require 'mini.diff'

diff.setup {
  view = {
    style = 'sign',
    signs = { add = '▏', change = '▏', delete = '▏' },
  },
  mappings = {
    apply = 'ghs',
    reset = 'ghr',
    textobject = 'gh',
  },
}

vim.keymap.set('n', '<leader>mdo', diff.toggle_overlay, { desc = 'Toggle diff overlay view' })
