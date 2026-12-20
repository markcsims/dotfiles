-- Bootstrap lazy.nvim if not installed
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    'git', 'clone', '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git', lazypath
  })
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
  -- Colorschemes & UI
  { 'EdenEast/nightfox.nvim', lazy = false, priority = 1000 },
  {
    'nvim-lualine/lualine.nvim',
    lazy = false,
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = {
      options = {
        theme = 'nightfox',
        section_separators = { '', '' },
        component_separators = { '', '' },
        icons_enabled = true,
        globalstatus = true,
      },
      sections = {
        lualine_a = { 'mode' },
        lualine_b = { 'branch', 'diff', 'diagnostics' },
        lualine_c = { { 'filename', path = 1 } },
        lualine_x = { 'encoding', 'fileformat', 'filetype' },
        lualine_y = { 'progress' },
        lualine_z = { 'location' },
      },
      tabline = {},
      extensions = { 'nvim-tree', 'quickfix', 'fugitive' },
    },
  },
  {
    'nvim-tree/nvim-tree.lua',
    cmd = { 'NvimTreeToggle', 'NvimTreeOpen', 'NvimTreeFocus', 'NvimTreeFindFile' },
    keys = {
      { '<C-n>', '<cmd>NvimTreeToggle<CR>', desc = 'Toggle file tree' },
    },
    opts = {},
  },
  {
    'akinsho/bufferline.nvim',
    version = '*',
    event = 'VeryLazy',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    keys = {
      { '<S-h>', '<cmd>BufferLineCyclePrev<CR>', desc = 'Previous buffer' },
      { '<S-l>', '<cmd>BufferLineCycleNext<CR>', desc = 'Next buffer' },
    },
    opts = {},
  },
  { 'tpope/vim-surround', event = 'VeryLazy' },
  { 'tpope/vim-repeat', event = 'VeryLazy' },
  {
    'tpope/vim-fugitive',
    cmd = { 'Git', 'G', 'Gdiffsplit', 'Gvdiffsplit', 'Gread', 'Gwrite', 'Ggrep', 'GMove', 'GDelete', 'GBrowse', 'Gclog' },
  },
  {
    'lewis6991/gitsigns.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    opts = {
      on_attach = function(bufnr)
        local gs = require('gitsigns')
        local function bmap(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
        end

        bmap('n', ']h', function()
          if vim.wo.diff then
            vim.cmd.normal({ ']c', bang = true })
          else
            gs.nav_hunk('next')
          end
        end, 'Next git hunk')

        bmap('n', '[h', function()
          if vim.wo.diff then
            vim.cmd.normal({ '[c', bang = true })
          else
            gs.nav_hunk('prev')
          end
        end, 'Previous git hunk')

        bmap('n', '<Leader>hs', gs.stage_hunk, 'Stage hunk')
        bmap('n', '<Leader>hr', gs.reset_hunk, 'Reset hunk')
        bmap('v', '<Leader>hs', function()
          gs.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
        end, 'Stage selected hunk')
        bmap('v', '<Leader>hr', function()
          gs.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') })
        end, 'Reset selected hunk')
        bmap('n', '<Leader>hp', gs.preview_hunk, 'Preview hunk')
        bmap('n', '<Leader>hb', function()
          gs.blame_line({ full = true })
        end, 'Blame line')
      end,
    },
  },
  {
    'folke/which-key.nvim',
    event = 'VeryLazy',
    opts = {
      preset = 'modern',
      spec = {
        { '<Leader>h', group = 'Git hunks' },
        { '<Leader>i', group = 'Inlay hints' },
        { '<Leader>t', group = 'Tabs' },
        { '<Leader>x', group = 'Trouble' },
      },
    },
    keys = {
      {
        '<Leader>?',
        function()
          require('which-key').show({ global = false })
        end,
        desc = 'Buffer local keymaps (which-key)',
      },
    },
  },

  -- LSP and completion
  { 'neovim/nvim-lspconfig' },
  {
    'zbirenbaum/copilot.lua',
    -- Create ~/.config/nvim/.no-copilot to disable Copilot on a machine
    cond = function() return vim.uv.fs_stat(vim.fn.stdpath('config') .. '/.no-copilot') == nil end,
    cmd = 'Copilot',
    event = 'InsertEnter',
    config = function()
      require('copilot').setup({
        panel = { enabled = false },
        suggestion = {
          enabled = true,
          auto_trigger = true,
          keymap = {
            accept = '<M-l>',
            accept_word = '<M-w>',
            accept_line = '<M-j>',
            next = '<M-]>',
            prev = '<M-[>',
            dismiss = '<C-]>',
          },
        },
      })

      -- Hide Copilot ghost text while the blink.cmp menu is open
      vim.api.nvim_create_autocmd('User', {
        pattern = 'BlinkCmpMenuOpen',
        callback = function()
          vim.b.copilot_suggestion_hidden = true
        end,
      })
      vim.api.nvim_create_autocmd('User', {
        pattern = 'BlinkCmpMenuClose',
        callback = function()
          vim.b.copilot_suggestion_hidden = false
        end,
      })
    end,
  },
  {
    'saghen/blink.cmp',
    version = '1.*',
    event = { 'InsertEnter', 'CmdlineEnter', 'BufReadPre', 'BufNewFile' },
    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    opts = {
      keymap = {
        preset = 'enter',
        ['<Tab>'] = { 'select_next', 'snippet_forward', 'fallback' },
        ['<S-Tab>'] = { 'select_prev', 'snippet_backward', 'fallback' },
      },
      appearance = {
        nerd_font_variant = 'mono',
      },
      completion = {
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 200,
        },
      },
      signature = { enabled = true },
      cmdline = {
        enabled = true,
        completion = {
          menu = { auto_show = true },
        },
      },
      sources = {
        default = { 'lsp', 'path', 'snippets', 'buffer' },
      },
      fuzzy = { implementation = 'prefer_rust_with_warning' },
    },
    opts_extend = { 'sources.default' },
  },

  -- TypeScript/JavaScript enhancements
  {
    'windwp/nvim-autopairs',
    event = 'InsertEnter',
    opts = {},
  },
  {
    'windwp/nvim-ts-autotag',
    event = 'InsertEnter',
    opts = {},
  },
  {
    'folke/ts-comments.nvim',
    event = 'VeryLazy',
    opts = {},
  },
  {
    'folke/trouble.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    cmd = 'Trouble',
    keys = {
      { '<Leader>xx', '<cmd>Trouble diagnostics toggle<cr>', desc = 'Diagnostics (Trouble)' },
      { '<Leader>xd', '<cmd>Trouble diagnostics toggle filter.buf=0<cr>', desc = 'Buffer Diagnostics (Trouble)' },
      { '<Leader>xl', '<cmd>Trouble loclist toggle<cr>', desc = 'Location List (Trouble)' },
      { '<Leader>xq', '<cmd>Trouble quickfix toggle<cr>', desc = 'Quickfix List (Trouble)' },
    },
    opts = {},
  },
  {
    'stevearc/conform.nvim',
    event = 'BufWritePre',
    cmd = 'ConformInfo',
    opts = {
      formatters_by_ft = {
        javascript = { 'prettier' },
        typescript = { 'prettier' },
        javascriptreact = { 'prettier' },
        typescriptreact = { 'prettier' },
        json = { 'prettier' },
        html = { 'prettier' },
        css = { 'prettier' },
        markdown = { 'prettier' },
        go = { 'goimports', 'gofmt' },
      },
      format_on_save = {
        timeout_ms = 500,
        lsp_format = 'fallback',
      },
    },
  },

  -- Neovim native plugins
  { 'nvim-lua/plenary.nvim', lazy = true },
  {
    'folke/snacks.nvim',
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
      picker = { enabled = true },
    },
    keys = {
      { '<Leader>ff', function() Snacks.picker.files({ hidden = true }) end, desc = 'Find files' },
      { '<Leader>fg', function() Snacks.picker.grep({ hidden = true }) end, desc = 'Live grep' },
      { '<Leader>fb', function() Snacks.picker.buffers() end, desc = 'Buffers' },
      { '<Leader>fh', function() Snacks.picker.help() end, desc = 'Help tags' },
      { '<Leader>fr', function() Snacks.picker.recent() end, desc = 'Recent files' },
      { '<Leader>fd', function() Snacks.picker.diagnostics() end, desc = 'Diagnostics' },
      { '<Leader>fs', function() Snacks.picker.lsp_symbols() end, desc = 'LSP symbols' },
      { '<Leader>fS', function() Snacks.picker.lsp_workspace_symbols() end, desc = 'LSP workspace symbols' },
      { 'gr', function() Snacks.picker.lsp_references() end, nowait = true, desc = 'Find references' },
    },
  },
  {
    'stevearc/oil.nvim',
    lazy = false,
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    keys = {
      { '-', '<cmd>Oil<cr>', desc = 'Open parent directory' },
    },
    opts = {
      default_file_explorer = true,
      view_options = {
        show_hidden = true,
      },
    },
  },
  -- Replaced by snacks.nvim picker; set enabled = true to switch back
  {
    'nvim-telescope/telescope.nvim',
    enabled = false,
    dependencies = { 'nvim-lua/plenary.nvim' },
    cmd = 'Telescope',
    keys = {
      {
        '<Leader>ff',
        function()
          require('telescope.builtin').find_files({ hidden = true })
        end,
        desc = 'Find files',
      },
      { '<Leader>fg', '<cmd>Telescope live_grep<cr>', desc = 'Live grep' },
      { '<Leader>fb', '<cmd>Telescope buffers<cr>', desc = 'Buffers' },
      { '<Leader>fh', '<cmd>Telescope help_tags<cr>', desc = 'Help tags' },
    },
    opts = {
      defaults = {
        hidden = true,
        vimgrep_arguments = {
          'rg',
          '--color=never',
          '--no-heading',
          '--with-filename',
          '--line-number',
          '--column',
          '--smart-case',
          '--hidden',
          '--glob', '!**/.git/*',
        },
        file_ignore_patterns = { 'node_modules', '^%.git/', 'dist/', 'build/' },
      },
    },
  },
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      -- On the 'main' branch, setup() only takes install_dir; highlighting
      -- and indent are enabled per buffer below. Parsers need tree-sitter-cli.
      local ts = require('nvim-treesitter')
      ts.install({
        "bash", "css", "dockerfile", "go", "gomod", "gosum", "gowork",
        "gitignore", "git_rebase", "graphql", "html", "javascript",
        "jsdoc", "json", "lua", "markdown", "markdown_inline", "regex",
        "scss", "tsx", "typescript", "vim", "yaml"
      })

      vim.api.nvim_create_autocmd('FileType', {
        callback = function(args)
          if pcall(vim.treesitter.start, args.buf) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
})

-- Options
vim.opt.backup = false
vim.opt.autowrite = true
vim.opt.ruler = true
vim.opt.timeoutlen = 500
vim.opt.hidden = true
vim.opt.incsearch = true
vim.opt.synmaxcol = 256
vim.opt.smarttab = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.copyindent = true
vim.opt.preserveindent = true
vim.opt.backspace = { 'indent', 'eol', 'start' }
vim.opt.showcmd = true
vim.opt.relativenumber = true
vim.opt.number = true
vim.opt.scrolloff = 3
vim.opt.shortmess:append('I')
vim.opt.smartindent = true
vim.opt.autoindent = true
vim.opt.showmatch = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.wrap = true
vim.opt.whichwrap:append('<,>,[,]')
vim.opt.textwidth = 80
vim.opt.colorcolumn = '80'
vim.opt.formatoptions = 'qrn1'
vim.opt.wildmenu = true
vim.opt.wildmode = { 'longest:full', 'full' }
vim.opt.backupdir = vim.fn.stdpath('data') .. '/backup//'
vim.opt.directory = vim.fn.stdpath('data') .. '/swap//'
vim.opt.undodir = vim.fn.stdpath('data') .. '/undo//'
vim.opt.undofile = true
vim.opt.spelllang = 'en_gb'
vim.opt.sessionoptions = { 'resize', 'winpos', 'winsize', 'buffers', 'tabpages', 'folds', 'curdir', 'help' }
vim.opt.list = true
vim.opt.listchars = { eol = '¬', tab = '>-', trail = '·', extends = '>', precedes = '<' }
vim.opt.background = 'dark'
vim.cmd('colorscheme carbonfox')

local map = vim.keymap.set
map('n', '<C-h>', '<C-w>h')
map('n', '<C-j>', '<C-w>j')
map('n', '<C-k>', '<C-w>k')
map('n', '<C-l>', '<C-w>l')
map('n', '<Leader>w', '<C-w>w', { desc = 'Next window' })
map('n', '<Leader>l', ':ls<CR>', { desc = 'List buffers' })
map('n', '<Leader>b', ':bp<CR>', { desc = 'Previous buffer' })
map('n', '<Leader>f', ':bn<CR>', { desc = 'Next buffer' })
map('n', '<Leader>g', ':e#<CR>', { desc = 'Alternate buffer' })
map('n', '<Leader>tf', ':tabnext<CR>', { desc = 'Next tab' })
map('n', '<Leader>tb', ':tabprev<CR>', { desc = 'Previous tab' })
map('n', '<Leader>tt', ':tabedit <Space>', { desc = 'New tab' })
map('n', '<Leader>tm', ':tabm <Space>', { desc = 'Move tab' })
map('n', '<Leader>td', ':tabclose<CR>', { desc = 'Close tab' })
map('n', '<C-y>', '"+y')
map('v', '<C-y>', '"+y')
map('n', '<Leader>ss', [[:let _s=@/ | %s/\s\+$//e | let @/=_s |<CR>]], { silent = true, desc = 'Strip trailing whitespace' })

-- LSP keymaps
map('n', 'gd', vim.lsp.buf.definition, { desc = 'Go to definition' })
map('n', 'gi', vim.lsp.buf.implementation, { desc = 'Go to implementation' })
map('n', 'K', vim.lsp.buf.hover, { desc = 'Hover documentation' })
map('n', '<Leader>rn', vim.lsp.buf.rename, { desc = 'Rename symbol' })
map('n', '<Leader>ca', vim.lsp.buf.code_action, { desc = 'Code actions' })
map('n', '<Leader>d', vim.diagnostic.open_float, { desc = 'Show diagnostics' })

-- Inlay hints (off by default; <leader>ih toggles)
vim.lsp.inlay_hint.enable(false)
map('n', '<Leader>ih', function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = 'Toggle inlay hints' })

-- Shared defaults for every language server (blink.cmp supplies extended LSP capabilities)

-- TypeScript/JavaScript LSP with enhanced settings
if vim.fn.executable('typescript-language-server') == 1 then
  vim.lsp.config('ts_ls', {
    settings = {
      typescript = {
        inlayHints = {
          includeInlayParameterNameHints = 'all',
          includeInlayFunctionParameterTypeHints = true,
          includeInlayVariableTypeHints = true,
          includeInlayPropertyDeclarationTypeHints = true,
        },
      },
      javascript = {
        inlayHints = {
          includeInlayParameterNameHints = 'all',
          includeInlayFunctionParameterTypeHints = true,
          includeInlayVariableTypeHints = true,
          includeInlayPropertyDeclarationTypeHints = true,
        },
      },
    },
  })
  vim.lsp.enable('ts_ls')
end

-- ESLint LSP
if vim.fn.executable('vscode-eslint-language-server') == 1 then
  -- Fix all ESLint problems on save (LspAttach keeps lspconfig's own eslint on_attach,
  -- which defines the LspEslintFixAll command)
  vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(args)
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      if client and client.name == 'eslint' then
        vim.api.nvim_create_autocmd('BufWritePre', {
          buffer = args.buf,
          command = 'LspEslintFixAll',
        })
      end
    end,
  })
  vim.lsp.enable('eslint')
end

-- LSP setup with availability checks
if vim.fn.executable('lua-language-server') == 1 then
  vim.lsp.enable('lua_ls')
end

if vim.fn.executable('gopls') == 1 then
  vim.lsp.config('gopls', {
    settings = {
      gopls = {
        analyses = {
          unusedparams = true,
          shadow = true,
          nilness = true,
          unusedwrite = true,
          useany = true,
        },
        staticcheck = true,
        gofumpt = true,
        usePlaceholders = true,
        completeUnimported = true,
        hints = {
          assignVariableTypes = true,
          compositeLiteralFields = true,
          compositeLiteralTypes = true,
          constantValues = true,
          functionTypeParameters = true,
          parameterNames = true,
          rangeVariableTypes = true,
        },
      },
    },
  })
  vim.lsp.enable('gopls')
end

vim.api.nvim_create_autocmd('BufNewFile', {
  pattern = '*.razor',
  command = 'set syntax=html',
})

-- Set .env files to use sh syntax
vim.api.nvim_create_autocmd({ 'BufRead', 'BufNewFile' }, {
  pattern = { '.env', '.env.*' },
  command = 'set filetype=sh',
})

vim.o.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  command = "checktime",
})
