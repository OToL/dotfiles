local M = {}

-- Winbar breadcrumb: class > method > ... for the cursor position.
-- Symbols come from the LSP (clangd, lua_ls, ...), with treesitter as the fallback.
-- No file path: bufferline already shows the file name.
--   <leader>; : pick a breadcrumb item (jump to it, or browse its siblings)
--   [; ];     : go to the start of the current context / select the next context
M.setup = function()
    require("dropbar").setup({
        bar = {
            sources = function(buf, _)
                local sources = require("dropbar.sources")
                local utils = require("dropbar.utils")
                if vim.bo[buf].ft == "markdown" then
                    return { sources.markdown }
                end
                if vim.bo[buf].buftype == "terminal" then
                    return {}
                end
                return { utils.source.fallback({ sources.lsp, sources.treesitter }) }
            end,
        },
    })

    local dropbar_api = require("dropbar.api")
    vim.keymap.set('n', "<leader>;", dropbar_api.pick, { desc = "Pick breadcrumb symbol" })
    vim.keymap.set('n', "[;", dropbar_api.goto_context_start, { desc = "Go to start of current context" })
    vim.keymap.set('n', "];", dropbar_api.select_next_context, { desc = "Select next context" })
end

return M
