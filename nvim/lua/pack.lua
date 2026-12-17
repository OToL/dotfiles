vim.api.nvim_create_autocmd('PackChanged', { callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if kind == 'delete' then return end

    if name == 'telescope-fzf-native.nvim' then
        local utils = require("utils")
        local plugin_path = vim.fn.stdpath('data') .. '/site/pack/core/opt/' .. name

        utils.run_cmd_sync({ 'cmake', '-S', '.', '-B', 'build', '-DCMAKE_BUILD_TYPE=Release' }, plugin_path)
        utils.run_cmd_sync({ 'cmake', '--build', 'build', '--config', 'Release' }, plugin_path)
        utils.run_cmd_sync({ 'cmake', '--install', 'build', '--prefix', 'build' }, plugin_path)
    end

    if name == 'UNL.nvim' then
        require("utils").run_cmd_sync({ 'cargo', 'build', '--release', '--manifest-path', 'scanner/Cargo.toml' }, ev.data.path)
    end

    if name == 'nvim-treesitter' and kind == 'update' then
        if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
        vim.cmd('TSUpdate')
    end

end })

local function github(name) return "https://github.com/" .. name end
local function codeberg(name) return "https://codeberg.org/".. name end

-- external plugins
vim.pack.add({
    github("catppuccin/nvim"),
    github("MunifTanjim/nui.nvim"),
    github("numToStr/Comment.nvim"),
    github("stevearc/dressing.nvim"),        -- UI widgets used by other modules e.g. Telescope
    github("MunifTanjim/exrc.nvim"),
    github("j-hui/fidget.nvim"),             -- UI widgets used by lsp e.g. spinning wheels
    github("lukas-reineke/indent-blankline.nvim"),
    github("kylechui/nvim-surround"),
    github("tpope/vim-dispatch"),
    github("NvChad/nvim-colorizer.lua"),
    github("stevearc/oil.nvim"),
    github("nvim-tree/nvim-web-devicons"),
    github("monaqa/dial.nvim"),              -- More increment/decrement e.g. date, boolean, etc.
    github("LunarVim/bigfile.nvim"),
    github("declancm/maximize.nvim"),
    -- github("lewis6991/gitsigns.nvim"),
    github("chentoast/marks.nvim"),
    github("nvim-telescope/telescope-live-grep-args.nvim"),
    github("nvim-lua/plenary.nvim"),
    github("nvim-telescope/telescope-fzf-native.nvim"),
    { src = github("nvim-treesitter/nvim-treesitter"), version = "main" },
    { src = github("nvim-treesitter/nvim-treesitter-textobjects"), version = "main" },
    { src = github("ColinKennedy/mega.logging"), version = vim.version.range('1.x') },
    github("nvim-neotest/nvim-nio"),
    github("ColinKennedy/mega.cmdparse"),
    github("windwp/nvim-autopairs"),
    github("rcarriga/nvim-dap-ui"),
    github("mfussenegger/nvim-dap-python"),
    github("jake-stewart/multicursor.nvim"),
    github("tpope/vim-repeat"),
    -- TODO: migrate to v3 once smart-splits-nvim/backend-wezterm is stable: add that backend plugin,
    -- set mux = { backend = 'smart-splits-backend-wezterm' } in setup, and point wezterm.lua's
    -- plugin.require at https://github.com/smart-splits-nvim/backend-wezterm
    { src = github("mrjones2014/smart-splits.nvim"), version = "v2.1.1-final" },

    github("mfussenegger/nvim-dap"),
    github("williamboman/mason.nvim"),
    github("WhoIsSethDaniel/mason-tool-installer.nvim"),
    github("rmccord7/p4.nvim"),              -- depends on mega.*, nio, telescope
    github("nvim-telescope/telescope.nvim"),
    github("ibhagwan/fzf-lua"),              -- file search only, see configs/fzf_lua.lua
    github("echasnovski/mini.statusline"),   -- depends on web devicons
    github("madskjeldgaard/cppman.nvim"),    -- depends on nui
    github("akinsho/bufferline.nvim"),       -- depends on webicons
    github("ray-x/lsp_signature.nvim"),
    github("Bekaboo/dropbar.nvim"),          -- winbar breadcrumb (LSP symbols, treesitter fallback)
    github("MeanderingProgrammer/render-markdown.nvim"), -- depends on treesitter (markdown, markdown_inline), web devicons
    codeberg("andyg/leap.nvim"),
    github("coder/claudecode.nvim"),         -- Claude Code IDE integration, native terminal (no snacks)
    github("taku25/UNL.nvim"),               -- UnrealDev core, Rust scanner built on PackChanged
    github("taku25/UnrealDev.nvim"),         -- depends on UNL
    github("taku25/UEP.nvim"),               -- depends on UNL
    github("taku25/UBT.nvim"),               -- depends on UNL
    github("taku25/ULG.nvim"),               -- depends on UNL
})

-- internal opt-in plugins
vim.cmd.packadd("nvim.undotree")

--------------------------------------------------------------------------------------------------------
---                                                                                                  --- 
---                                        CONFIGS                                                   ---
---                                                                                                  ---
--------------------------------------------------------------------------------------------------------
require("ibl").setup({
   indent = { char = "┊" },
})
require("nvim-web-devicons").set_icon({
    gql = {
        icon = "",
        color = "#e535ab",
        cterm_color = "199",
        name = "GraphQL",
    },
})
require("configs.mini_statusline").setup()

require("configs.dial").setup()
require("configs.oil").setup()
require("configs.telescope").setup()
require("configs.fzf_lua").setup()
require("configs.autopairs").setup()
require("configs.multicursor").setup()
require("configs.dap").setup()
require("colorizer").setup()
require("fidget").setup()
require("Comment").setup()
require("catppuccin").setup()

require("claudecode").setup({
        terminal = {
            provider = "native",
            split_side = "right",
            split_width_percentage = 0.4,
        }})
    vim.keymap.set('n', "<leader>ic", "<cmd>ClaudeCode<cr>", { desc = "Toggle Claude" })
    -- Windows: WezTerm sends CTRL+, as CTRL+F12 since ConPTY can't carry CTRL+, (see .wezterm.lua);
    -- nvim decodes CTRL+F12 (CSI 24;5~) as <F36> via xterm terminfo
    require("utils").set_multi_keymap({ 'n', 't' }, { "<C-,>", "<F36>" }, "<cmd>ClaudeCode<cr>",
        { desc = "Toggle Claude (also from its terminal)" })
    vim.keymap.set('n', "<leader>if", "<cmd>ClaudeCodeFocus<cr>", { desc = "Focus Claude" })
    vim.keymap.set('n', "<leader>ir", "<cmd>ClaudeCode --resume<cr>", { desc = "Resume Claude" })
    vim.keymap.set('n', "<leader>ib", "<cmd>ClaudeCodeAdd %<cr>", { desc = "Add current buffer to Claude" })
    vim.keymap.set('v', "<leader>is", "<cmd>ClaudeCodeSend<cr>", { desc = "Send selection to Claude" })
    vim.keymap.set('n', "<leader>ia", "<cmd>ClaudeCodeDiffAccept<cr>", { desc = "Accept Claude diff" })
    vim.keymap.set('n', "<leader>id", "<cmd>ClaudeCodeDiffDeny<cr>", { desc = "Deny Claude diff" })
    -- re-send the current file as editor context: Claude Code drops a repeat of the same file,
    -- so send an empty update first, then the current one
    vim.keymap.set('n', "<leader>ie", function()
        local sel = require("claudecode.selection")
        sel.send_selection_update({
            text = "", filePath = "", fileUrl = "",
            selection = { start = { line = 0, character = 0 }, ["end"] = { line = 0, character = 0 }, isEmpty = true },
        })
        vim.defer_fn(sel.send_current_selection, 200)
    end, { desc = "Re-send editor context to Claude" })
    -- :restart restores its session with `edit term://...//<pid>:claude`, which starts a second claude
    -- that claudecode doesn't manage. Wipe such buffers (this kills their job) and keep claudecode's own,
    -- which maximize.nvim's session restore reuses. If one was wiped, the panel was open before the restart:
    -- reopen it through claudecode with --continue (latest conversation in the cwd), keeping the focus.
    vim.api.nvim_create_autocmd("SessionLoadPost", {
        callback = function()
            local terminal = require("claudecode.terminal")
            local managed = terminal.get_active_terminal_bufnr()
            local wiped = false
            for _, buf in ipairs(vim.api.nvim_list_bufs()) do
                local name = vim.api.nvim_buf_get_name(buf):lower()
                if buf ~= managed and vim.bo[buf].buftype == "terminal" and name:match("^term://.*//%d+:.*claude") then
                    vim.api.nvim_buf_delete(buf, { force = true })
                    wiped = true
                end
            end
            if wiped and not managed then
                vim.schedule(function()
                    local win = vim.api.nvim_get_current_win()
                    terminal.open({}, "--continue")
                    if vim.api.nvim_win_is_valid(win) then
                        vim.api.nvim_set_current_win(win)
                        -- terminal.open() ran startinsert in the Claude window; it takes effect after this
                        -- callback, i.e. in the window we just switched back to, so cancel it
                        vim.cmd("stopinsert")
                    end
                end)
            end
        end,
    })

require('maximize').setup({
        plugins = {
            dapui = { enable = true },
        }
    })
    -- maximize.nvim force-deletes every buffer with a non-empty 'bufhidden' before saving its session,
    -- which kills claudecode's terminal (bufhidden=hide) and its job. Treat terminals as restorable:
    -- the session restores them with `buffer term://...` when the buffer exists, so the same job is reused.
    local maximize_utils = require('maximize.utils')
    local is_restorable = maximize_utils.is_restorable
    maximize_utils.is_restorable = function(buffer)
        if vim.bo[buffer].buftype == 'terminal' then
            return true
        end
        return is_restorable(buffer)
    end
    vim.keymap.set('n', "<c-w>z", "<cmd>lua require('maximize').toggle()<cr>", { desc = "Toggle maximize" })

-- has to be before buffer line
vim.cmd.colorscheme("catppuccin")

require("bufferline").setup({ highlights = require("catppuccin.special.bufferline").get_theme() })
require('bigfile').setup({filesize = 10})
-- require('gitsigns').setup()

-- requires disabling built-in vim `exrc` (see options.lua)
require("exrc").setup({
  files = {
    ".nvim.lua",
    ".nvimrc.lua",
    ".nvimrc",
    ".exrc.lua",
    ".exrc",
}})

require("leap")
    vim.keymap.set('n', "<leader>bl", "<Plug>(leap)")
    vim.keymap.set('n', "<leader>bL", "<Plug>(leap-anywhere)")

require('smart-splits').setup(
    {
        multiplexer_integration = 'wezterm',
        disable_multiplexer_nav_when_zoomed = false,
    })
    vim.keymap.set('n', '<C-h>', require('smart-splits').move_cursor_left)
    vim.keymap.set('n', '<C-j>', require('smart-splits').move_cursor_down)
    vim.keymap.set('n', '<C-k>', require('smart-splits').move_cursor_up)
    vim.keymap.set('n', '<C-l>', require('smart-splits').move_cursor_right)

require("configs.marks").setup()

require("configs.treesitter").setup()
require("configs.dropbar").setup()

-- In-buffer Markdown rendering (raw text shown on the cursor line / in insert mode)
require("render-markdown").setup({
    completions = { lsp = { enabled = true } },
})
    vim.keymap.set('n', "<leader>tm", "<cmd>RenderMarkdown toggle<cr>", { desc = "Toggle Markdown rendering" })

require("mason").setup({
    ui = { icons = { package_installed = "✓", package_pending = "➜", package_uninstalled = "✗" } }
})
require("mason-tool-installer").setup({
    ensure_installed = {
        -- LSP servers
        'lua-language-server',
        'rust-analyzer',
        'clangd',
        'json-lsp',
        'html-lsp',
        'cmake-language-server',
        'pyright',
        -- formatters / linters
        'black',
        'mypy',
        'pylint',
        'isort',
        -- debuggers
        'debugpy',
        'codelldb',
        'cpptools',
    }
})
require("configs.lsp").setup()
require("configs.udev").setup()
