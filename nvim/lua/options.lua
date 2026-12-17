vim.g.have_nerd_font = true

vim.opt.wrapscan = true                 -- wrap when reaching end of list e.g. quickfix list

vim.opt.fileencoding="utf-8"            -- the encoding written to a file
vim.opt.clipboard:append("unnamedplus") -- allows neovim to access the system clipboard
vim.opt.visualbell = false              -- enable/disable vim bell

vim.opt.hlsearch = true                 -- highlight all matches on previous search pattern
vim.opt.incsearch = true                -- performs search while typing
vim.opt.ignorecase = true               -- ignore case when searching
vim.opt.smartcase = true                -- search is case sensitive only when using capitals
vim.opt.showmatch = true                -- shows all matches of the current search
vim.opt.inccommand = 'split'            -- preview substitutions live, as you type!

vim.opt.number = true                   -- show line numbers in the margin
vim.opt.numberwidth = 1                 -- set number column width {default 4}
vim.opt.relativenumber = true           -- show relative line numbers in the margin

vim.opt.scrolloff = 4                   -- scrolls the text so that there are always at least N lines visible above and below the cursor
vim.opt.sidescrolloff = 4               -- scrolls the text so that there are always at least N lines visible to the left and right of the cursor
vim.opt.colorcolumn = "200"             -- vertical bar showing max characters per line
vim.opt.signcolumn="yes"                -- always show the sign column, otherwise it would shift the text each time

vim.opt.backup = false                  -- creates a backup file
vim.opt.writebackup = false             -- if a file is being edited by another program, it is not allowed to be edited
vim.opt.undofile = true                 -- enable persistent undo i.e. undo history is written to a file
vim.opt.swapfile = false                -- creates a swapfile

vim.opt.autoindent = true               -- copy indent from current line when starting a new line 
vim.opt.smartindent = true              -- indenting behavior depends on the language/context
vim.opt.breakindent = true              -- enable break indent
vim.opt.expandtab = true                -- convert tabs to spaces
vim.opt.tabstop = 4                     -- insert 4 spaces for a tab
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4                  -- number of spaces inserted for each indentation

vim.opt.updatetime = 250                -- faster completion (4000ms default)
vim.opt.ttimeoutlen = 10                -- Wait 10ms for key codes (default 50ms)
vim.opt.hidden = true                   -- keep buffers opened when switching to another one
vim.opt.cursorline = true               -- highlight the current line
vim.opt.showmode = false                -- show current mode (insert, normal, etc.) at the bottom of the screen
vim.opt.showcmd  = true                 -- show (partial) command in the last line of the screen
vim.opt.wrap = false                    -- display lines as one long line
vim.opt.mouse = "a"                     -- enable mouse usage

vim.opt.splitbelow = true               -- force all horizontal splits to go below current window
vim.opt.splitright = true               -- force all vertical splits to go to the right of current window
vim.opt.equalalways = false             -- opening/closing a split (e.g. Claude toggle) doesn't resize the other windows; <C-w>= to equalize
vim.opt.termguicolors = true            -- Enables 24-bit RGB color

vim.opt.iskeyword:append("-")           -- consider string-string as whole word
vim.opt.isfname:append("@-@")
vim.opt.completeopt = { "menu", "menuone", "noselect", "popup" }

vim.cmd "set whichwrap+=h,l"            -- Allow specified keys that move the cursor left/right to move to the previous/next line when the cursor is on the first/last character in the line.

-- Folding: ranges come from vim.treesitter.foldexpr() (configs/treesitter.lua)
vim.o.foldcolumn = '1'
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99
vim.o.foldenable = true
vim.o.foldtext = ""     -- first line of the fold, with syntax highlighting
vim.o.fillchars = "fold: ,foldopen:\u{f107},foldclose:\u{f105},foldsep: "  -- nerd font angle down / right

vim.o.guifont = "JetBrainsMono Nerd Font Mono:h9"

-- Same list as vim-dispatch but without 'tmux'
-- I have removed it because it is causing all panes to show up when invoking :Make
vim.cmd "let g:dispatch_handlers = ['job', 'screen', 'terminal', 'windows', 'iterm', 'x11', 'headless']"
