local utils = require("utils")
local vim_config_path = vim.call("stdpath", "config")

-- prevent space from moving the cursor forward
vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })
-- remap space as leader key
vim.g.maplocalleader = " "
vim.g.mapleader = " "

vim.keymap.set('n', "<leader>lc", "<cmd>e ~/.config<CR>", { desc = "[L]oad the [c]onfigurations root" })
vim.keymap.set('n', "<leader>ln", "<cmd>e " .. utils.joinPaths(vim_config_path, "lua") .. "<CR>")
vim.keymap.set('n', "<leader>lk", "<cmd>e " .. utils.joinPaths(vim_config_path, "lua", "keymappings.lua") .. "<CR>", { desc = "[L]oad [k]eymappings.lua" })
vim.keymap.set('n', "<leader>lo", "<cmd>e " .. utils.joinPaths(vim_config_path, "lua", "options.lua") .. "<CR>", { desc = "[L]oad [o]options.lua" })
vim.keymap.set('n', "<leader>lp", "<cmd>e " .. utils.joinPaths(vim_config_path, "lua", "pack.lua") .. "<CR>", { desc = "[L]oad [p]ack.lua" })
-- wezterm uses ~/.wezterm.lua on Windows, ~/.config/wezterm/wezterm.lua elsewhere ($WEZTERM_CONFIG_FILE overrides both)
local wezterm_config_path = vim.env.WEZTERM_CONFIG_FILE
  or (vim.fn.has("win32") == 1 and "~/.wezterm.lua")
  or "~/.config/wezterm/wezterm.lua"
vim.keymap.set('n', "<leader>lw", function() vim.cmd.edit(wezterm_config_path) end, { desc = "[L]oad [w]ezterm config" })
-- yazi reads %APPDATA%\yazi\config on Windows, ~/.config/yazi elsewhere ($YAZI_CONFIG_HOME overrides both)
local yazi_config_path = vim.env.YAZI_CONFIG_HOME
  or (vim.fn.has("win32") == 1 and utils.joinPaths(vim.env.APPDATA, "yazi", "config"))
  or "~/.config/yazi"
vim.keymap.set('n', "<leader>ly", function() vim.cmd.edit(yazi_config_path) end, { desc = "[L]oad [y]azi" })

-- more practical insert mode exit
vim.keymap.set('i', "jk", "<ESC>")
vim.keymap.set('t', "jk", "<C-\\><C-n>", { silent = false })

-- visual studio block move up/down
vim.keymap.set('v', "<M-j>", ":m '>+1<CR>gv=gv")
vim.keymap.set('v', "<M-k>", ":m '<-2<CR>gv=gv")

-- keep the cursor at its current position after joing lines
vim.keymap.set('n', "J", "mzJ`z")

-- window operations
vim.keymap.set('n', "<C-h>", "<C-w>h")
vim.keymap.set('n', "<C-j>", "<C-w>j")
vim.keymap.set('n', "<C-k>", "<C-w>k")
vim.keymap.set('n', "<C-l>", "<C-w>l")
vim.keymap.set('n', "<C-up>", "3<c-w>+")
vim.keymap.set('n', "<C-down>", "3<c-w>-")
vim.keymap.set('n', "<C-left>", "3<c-w><")
vim.keymap.set('n', "<C-right>", "3<c-w>>")
vim.keymap.set("n", "<M-w>", ":close<CR>", { desc = "[S]plit kill" })
vim.keymap.set('n', "<M-f>", "<cmd>lua require('utils').close_floating_windows()<cr>", { desc = "Close all floating windows" })

-- insert mode cursor move
vim.keymap.set('i', "<C-h>", "<Left>")
vim.keymap.set('i', "<C-j>", "<Down>")
vim.keymap.set('i', "<C-k>", "<Up>")
vim.keymap.set('i', "<C-l>", "<Right>")

-- delete text without filling default register
vim.keymap.set('n', "x", '"_x')
vim.keymap.set('x', "<leader>p", '"_dP')
vim.keymap.set({ 'v', 'n' }, "<leader>d", '"_d')

-- increment/decrement
vim.keymap.set('n', '<leader>+', '<C-a>')
vim.keymap.set('n', '<leader>-', '<C-x>')

-- jumps and scrolling
vim.keymap.set('n', "n", "nzzzv")
vim.keymap.set('n', "N", "Nzzz")
vim.keymap.set('n', "<C-o>", "<C-o>zz")
vim.keymap.set('n', "<C-i>", "<C-i>zz")
vim.keymap.set('n', "*", "*zz", { noremap = false, silent = false })
vim.keymap.set('n', "#", "#zz", { noremap = false, silent = false })

vim.keymap.set('n', "]]", "]]zz")
vim.keymap.set('n', "[]", "[]zz")
vim.keymap.set('n', "][", "][zz")
vim.keymap.set('n', "<M-k>", "5<C-y>")
vim.keymap.set('n', "<M-j>", "5<C-e>")

-- location list is local to a buffer (e.g. search results in current file) as opposed to quick-fix which is cross buffer (e.g. project compilation errors)
-- quick-fix list (:copen, :cclose/ccl, etc.) navigation
vim.keymap.set("n", "<F4>", "<cmd>cnext<CR>zz")
vim.keymap.set("n", "<S-F4>", "<cmd>cprev<CR>zz")
vim.keymap.set('n', '<leader>qo', ':copen<CR>', { noremap = true, silent = true })
vim.keymap.set('n', '<leader>qc', ':cclose<CR>', { noremap = true, silent = true })
-- :cc jump to current entry in quick fix list
vim.keymap.set('n', "<leader>tq", "<cmd>lua require('utils').toggle_qf()<cr>", { desc = "Toggle quick-fix list" })
-- location list (:lopen, :lclose/lcl, etc.) navigation
vim.keymap.set("n", "<F3>", "<cmd>lnext<CR>zz")
vim.keymap.set("n", "<S-F3>", "<cmd>lprev<CR>zz")

vim.keymap.set('n', 'zO', "<cmd>lua require('ufo').openAllFolds()<CR>")
vim.keymap.set('n', 'zC', "<cmd>lua require('ufo').closeAllFolds()<CR>")
vim.keymap.set('n', 'zk', "<cmd>lua require('ufo').peekFoldedLinesUnderCursor()<CR>")

-- yank from cursor to the end of line
vim.keymap.set('n', "Y", "y$")

-- Cahnge 'o'/'O' to not enter insertion mode after adding line
vim.keymap.set('n', "o", "o<esc>")
vim.keymap.set('n', "O", "O<esc>")
vim.keymap.set('n', "<M-O>", "O")
vim.keymap.set('n', "<M-o>", "o")
vim.keymap.set('i', "<M-O>", "<C-o>O")
vim.keymap.set('i', "<M-o>", "<C-o>o")

-- Expand to the current file's directory path
vim.keymap.set('c', "<C-w>d", "getcmdtype() == ':' ? expand('%:p:h').'/' : '%%'", { expr = true, noremap = true })
-- Expand to the current file's full path
vim.keymap.set('c', "<C-w>p", "getcmdtype() == ':' ? expand('%:p') : ''", { expr = true, noremap = true })
-- Expand to the file name with extension
vim.keymap.set('c', "<C-w>n", "getcmdtype() == ':' ? expand('%:t') : ''", { expr = true, noremap = true })
-- Expand to the current file relative path (absolute when the file is not in the current workspace)
vim.keymap.set('c', "<C-w>r", "getcmdtype() == ':' ? expand('%:.') : ''", { expr = true, noremap = true })
-- Copy current buffer name to clipboard
vim.keymap.set('n', "<leader>yf", function()
    local file_name = vim.fn.expand('%:t')
    vim.fn.setreg("+", file_name)
    vim.fn.setreg("0", file_name)
end, { expr = true, noremap = true })
-- Copy current buffer full path to clipboard
vim.keymap.set('n', "<leader>yp", function()
    local full_path = vim.fn.expand('%:p')
    vim.fn.setreg("+", full_path)
    vim.fn.setreg("0", full_path)
end, { expr = true, noremap = true })
-- Copy current buffer workspace relative path to clipboard
vim.keymap.set('n', "<leader>yP", function()
    local rel_path = vim.fn.expand('%:.')
    vim.fn.setreg("+", rel_path)
    vim.fn.setreg("0", rel_path)
end, { expr = true, noremap = true })
-- Copy current buffer directory path to clipboard
vim.keymap.set('n', "<leader>yd", function()
    local dir_path = vim.fn.expand('%:p:h')
    vim.fn.setreg("+", dir_path)
    vim.fn.setreg("0", dir_path)
end, { expr = true, noremap = true })
-- Copy current buffer workspace relative directory path to clipboard
vim.keymap.set('n', "<leader>yD", function()
    local rel_dir_path = vim.fn.expand('%:p:.:h')
    vim.fn.setreg("+", rel_dir_path)
    vim.fn.setreg("0", rel_dir_path)
end, { expr = true, noremap = true })

-- navigate buffers
vim.keymap.set('n', "<M-l>", ":bnext<CR>")
vim.keymap.set('n', "<M-h>", ":bprevious<CR>")

-- stay in visual mode while indenting
vim.keymap.set('v', "<", "<gv")
vim.keymap.set('v', ">", ">gv")

-- formatting
vim.keymap.set("n", "==", vim.lsp.buf.format, { noremap = true, silent = true })
vim.keymap.set({ 'x', 'v' }, "=", vim.lsp.buf.format, { noremap = true, silent = true })

-- buffer operations
-- :Bd deletes a buffer but keeps its windows: each window showing it switches to another file buffer
-- (alternate first, then any listed normal buffer, else an empty one) instead of being closed like with :bd
vim.api.nvim_create_user_command("Bd", function(opts)
    local buf = opts.args ~= "" and vim.fn.bufnr(opts.args) or vim.api.nvim_get_current_buf()
    if buf == -1 then
        vim.notify("No matching buffer: " .. opts.args, vim.log.levels.ERROR)
        return
    end
    if vim.bo[buf].modified and not opts.bang then
        vim.notify("Buffer has unsaved changes (add ! to discard)", vim.log.levels.ERROR)
        return
    end

    local function is_file_buf(b)
        return b ~= buf and vim.api.nvim_buf_is_valid(b) and vim.bo[b].buflisted and vim.bo[b].buftype == ""
    end

    for _, win in ipairs(vim.fn.win_findbuf(buf)) do
        vim.api.nvim_win_call(win, function()
            local alt = vim.fn.bufnr("#")
            if not is_file_buf(alt) then
                alt = nil
                for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
                    if is_file_buf(info.bufnr) then
                        alt = info.bufnr
                        break
                    end
                end
            end
            if alt then
                vim.api.nvim_win_set_buf(win, alt)
            else
                vim.cmd("enew")
            end
        end)
    end

    vim.cmd((opts.bang and "bd! " or "bd ") .. buf)
end, { bang = true, nargs = "?", complete = "buffer", desc = "Delete buffer, keep windows" })

-- typing :bd / :bd! runs :Bd (only when it is the whole command, so :bdelete and others are untouched)
vim.cmd([[cnoreabbrev <expr> bd (getcmdtype() == ':' && getcmdline() ==# 'bd') ? 'Bd' : 'bd']])

vim.keymap.set('n', "<leader>bd", "<cmd>Bd!<CR>", { desc = "[B]uffer [D]elete" })
vim.keymap.set('n', "<leader>bf", "<cmd>Telescope current_buffer_fuzzy_find<CR>", { desc = "[B]uffer [F]uzzy find" })
vim.keymap.set('n', "<leader>bk", function()
    local current = vim.api.nvim_get_current_buf()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        -- only listed normal buffers: keep terminals (Claude Code, :terminal), help, quickfix and plugin buffers
        -- modified buffers are kept; pcall so an unexpected refusal does not abort the loop
        if buf ~= current and vim.bo[buf].buftype == "" and vim.bo[buf].buflisted and not vim.bo[buf].modified then
            pcall(vim.api.nvim_buf_delete, buf, { force = false })
        end
    end
end, { desc = "[B]uffer [K]ill all other file buffers" })

-- Search
vim.keymap.set('n', "<leader>sf", function() require('fzf-lua').files() end, { desc = "[S]earch [F]ile" })
vim.keymap.set('n', "<leader>sb", "<cmd>lua require('telescope.builtin').buffers()<cr>", { desc = "[S]earch [B]uffer" })
vim.keymap.set('n', "<leader>so", "<cmd>Telescope oldfiles<cr>", { desc = "[S]earch [o]ld files" })
vim.keymap.set('n', "<leader>sr", "<cmd>Telescope registers<cr>", { desc = "[S]earch [R]egister" })
vim.keymap.set('n', "<leader>sk", "<cmd>Telescope keymaps<cr>", { desc = "[S]earch [K]ey remapping" })
vim.keymap.set('n', "<leader>sc", "<cmd>Telescope commands<cr>", { desc = "[S]earch [C]ommand" })
vim.keymap.set('n', "<leader>sC", "<cmd>Telescope colorscheme<cr>", { desc = "[S]earch [C]olor scheme" })
vim.keymap.set('n', "<leader>sm", "<cmd>Telescope man_pages<cr>", { desc = "[S]earch [m]an page" })
vim.keymap.set("n", "<leader>sg", ":lua require('telescope').extensions.live_grep_args.live_grep_args()<CR>")
vim.keymap.set('n', "<leader>sd", "<cmd>Telescope diagnostics<cr>", { desc = "[S]earch [D]iagnostics" })

-- Cpp man
vim.keymap.set("n", "<leader>cc", function() require('cppman').open_cppman_for(vim.fn.expand("<cword>")) end)
vim.keymap.set("n", "<leader>cm", function() require('cppman').input() end)

-- Misc
vim.keymap.set('n', "<ESC>", "<cmd>noh<cr>", { desc = "Delete last search highlight" })
