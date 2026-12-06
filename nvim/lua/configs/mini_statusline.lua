local M = {}

M.setup = function ()
    local statusline = require('mini.statusline')
    -- Customized because, by default, mini statusline plugin does not show macro recording status which can be misleading
    -- because it breaks INSERT mode auto-completion
    statusline.setup({
        content = {
            active = function()
                local mode, mode_hl = statusline.section_mode({ trunc_width = 120 })
                local git           = statusline.section_git({ trunc_width = 75 })
                local diagnostics   = statusline.section_diagnostics({ trunc_width = 75 })
                local filename      = statusline.section_filename({ trunc_width = 140 })
                local fileinfo      = statusline.section_fileinfo({ trunc_width = 120 })
                -- Explicit line/column labels and the cursor line's percentage through the file (%p);
                -- narrow windows drop the totals and line length
                local location      = statusline.is_truncated(75) and 'Ln %l %p%% Col %v'
                    or 'Ln %l/%L %p%% │ Col %v/%{virtcol("$") - 1}'
                local search        = statusline.section_searchcount({ trunc_width = 75 })
                local unreal        = statusline.is_truncated(140) and '' or require('configs.udev').preset_label()

                -- Add recording indicator
                local recording = vim.fn.reg_recording()
                if recording ~= '' then
                    recording = ' RECORDING @' .. recording
                end

                return statusline.combine_groups({
                    { hl = mode_hl,                  strings = { mode } },
                    { hl = 'MiniStatuslineDevinfo',  strings = { git, diagnostics } },
                    '%<', -- Mark general truncate point
                    { hl = 'MiniStatuslineFilename', strings = { filename } },
                    '%=', -- End left alignment
                    { hl = 'MiniStatuslineFilename', strings = { recording } },
                    -- devinfo and fileinfo share colors in catppuccin: a bar separates the preset from the file info
                    { hl = 'MiniStatuslineFileinfo', strings = { unreal ~= '' and (unreal .. ' │') or '', fileinfo } },
                    { hl = mode_hl,                  strings = { search, location } },
                })
            end,
        },
    })
end

return M
