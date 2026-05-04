-- ============================================================================
-- Options
-- ============================================================================
vim.g.mapleader      = " "
vim.g.maplocalleader = " "

local opt = vim.opt
opt.number         = true
opt.relativenumber = true
opt.wrap           = false
opt.tabstop        = 2
opt.shiftwidth     = 2
opt.expandtab      = true
opt.signcolumn     = "yes"
opt.termguicolors  = true
opt.cursorline     = true
opt.scrolloff      = 8
opt.undofile       = true
opt.ignorecase     = true
opt.smartcase      = true
opt.splitright     = true
opt.splitbelow     = true
opt.updatetime     = 250

-- ============================================================================
-- Autocmds
-- ============================================================================

-- LSP keymaps on attach
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local map = function(lhs, rhs, desc)
      vim.keymap.set('n', lhs, rhs, { buffer = ev.buf, desc = desc })
    end
    map('gd',         vim.lsp.buf.definition,     'Go to definition')
    map('gD',         vim.lsp.buf.declaration,    'Go to declaration')
    map('gr',         vim.lsp.buf.references,     'References')
    map('gi',         vim.lsp.buf.implementation, 'Implementation')
    map('K',          vim.lsp.buf.hover,           'Hover docs')
    map('<leader>cr', vim.lsp.buf.rename,          'Rename symbol')
    map('<leader>ca', vim.lsp.buf.code_action,     'Code action')
  end,
})

-- Treesitter update on plugin change
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == 'nvim-treesitter' and kind == 'update' then
      if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
      vim.cmd('TSUpdate')
    end
  end,
})

-- ============================================================================
-- Plugins
-- ============================================================================
vim.pack.add({
  'https://github.com/nvim-mini/mini.nvim',
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/nvim-treesitter/nvim-treesitter',
  'https://github.com/stevearc/conform.nvim',
  'https://github.com/lewis6991/gitsigns.nvim',
  'https://github.com/kdheepak/lazygit.nvim',
  'https://github.com/folke/which-key.nvim',
  'https://github.com/jakewvincent/mkdnflow.nvim'
})

-- ============================================================================
-- Colorscheme
-- ============================================================================
vim.cmd.colorscheme('miniwinter')

-- ============================================================================
-- Mini
-- ============================================================================
require('mini.basics').setup()
require('mini.completion').setup()
require('mini.statusline').setup()
require('mini.pairs').setup()
require('mini.surround').setup()
require('mini.files').setup()
require('mini.pick').setup()
require('mini.comment').setup()
require('mini.icons').setup()
require('mkdnflow').setup()
require('mini.tabline').setup()

-- ============================================================================
-- Treesitter
-- ============================================================================
require('nvim-treesitter.configs').setup({
  ensure_installed = {
    'php', 'javascript', 'typescript', 'tsx',
    'html', 'css', 'json', 'lua',
  },
  highlight = { enable = true },
  indent    = { enable = true },
})

-- ============================================================================
-- LSP
-- ============================================================================
-- tailwindcss: scan php files for class names (Laravel blade)
vim.lsp.config('tailwindcss', {
  settings = {
    tailwindCSS = {
      includeLanguages = { php = 'html' },
    },
  },
})

vim.lsp.enable({ 'intelephense', 'ts_ls', 'tailwindcss', 'html', 'cssls' })

-- ============================================================================
-- Formatting
-- ============================================================================
require('conform').setup({
  formatters_by_ft = {
    php        = { 'pint' },
    javascript = { 'prettier' },
    typescript = { 'prettier' },
    html       = { 'prettier' },
    css        = { 'prettier' },
    json       = { 'prettier' },
  },
  format_on_save = { timeout_ms = 500, lsp_fallback = true },
})

-- ============================================================================
-- Git
-- ============================================================================
require('gitsigns').setup({
  on_attach = function(bufnr)
    local gs = package.loaded.gitsigns
    local map = function(lhs, rhs, desc)
      vim.keymap.set('n', lhs, rhs, { buffer = bufnr, desc = desc })
    end
    map(']h',         gs.next_hunk,  'Next hunk')
    map('[h',         gs.prev_hunk,  'Prev hunk')
    map('<leader>hs', gs.stage_hunk, 'Stage hunk')
    map('<leader>hr', gs.reset_hunk, 'Reset hunk')
    map('<leader>hb', gs.blame_line, 'Blame line')
    map('<leader>hd', gs.diffthis,   'Diff this')
  end,
})

-- ============================================================================
-- Which Key
-- ============================================================================
require('which-key').setup()
require('which-key').add({
  { '<leader>f', group = 'Find' },
  { '<leader>c', group = 'Code' },
  { '<leader>h', group = 'Hunk' },
  { '<leader>g', group = 'Git' },
})

-- ============================================================================
-- Keymaps
-- ============================================================================
local map = function(lhs, rhs, desc)
  vim.keymap.set('n', lhs, rhs, { desc = desc })
end

-- Buffer toggle
vim.keymap.set('n', '<Tab>', '<C-^>', { desc = 'Switch to last buffer' })

-- Files
map('<leader>e',  function() MiniFiles.open() end,                             'File explorer')

-- Fuzzy find
map('<leader><leader>', '<cmd>Pick files<cr>', 'Find files')
map('<leader>ff', '<cmd>Pick files<cr>',     'Find files')
map('<leader>fg', '<cmd>Pick grep_live<cr>', 'Live grep')
map('<leader>fb', '<cmd>Pick buffers<cr>',   'Buffers')
map('<leader>fh', '<cmd>Pick help<cr>',      'Help')

-- Code
map('<leader>cf', function() require('conform').format({ async = true }) end, 'Format file')
map('<leader>cd', vim.diagnostic.open_float,                                  'Line diagnostics')
map(']d',         vim.diagnostic.goto_next,                                   'Next diagnostic')
map('[d',         vim.diagnostic.goto_prev,                                   'Prev diagnostic')

-- Git
map('<leader>gg', '<cmd>LazyGit<cr>', 'LazyGit')

-- Terminal
local term_buf, term_win = nil, nil
local function toggle_term()
  if term_win and vim.api.nvim_win_is_valid(term_win) then
    vim.api.nvim_win_close(term_win, false)
    term_win = nil
    return
  end
  local width  = math.floor(vim.o.columns * 0.85)
  local height = math.floor(vim.o.lines   * 0.80)
  local col    = math.floor((vim.o.columns - width)  / 2)
  local row    = math.floor((vim.o.lines   - height) / 2)
  if not term_buf or not vim.api.nvim_buf_is_valid(term_buf) then
    term_buf = vim.api.nvim_create_buf(false, true)
  end
  term_win = vim.api.nvim_open_win(term_buf, true, {
    relative = 'editor', width = width, height = height,
    col = col, row = row, style = 'minimal', border = 'rounded',
  })
  if vim.bo[term_buf].buftype ~= 'terminal' then
    vim.fn.termopen(vim.o.shell)
  end
  vim.cmd('startinsert')
end

vim.keymap.set({ 'n', 't' }, '<leader>t', toggle_term, { desc = 'Toggle terminal' })
vim.keymap.set('t', '<Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })
