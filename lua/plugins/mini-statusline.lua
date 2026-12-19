-- nvim/lua/plugins/mini-statusline.lua
local statusline = require("mini.statusline")

local function location_in_percent()
    if statusline.is_truncated(75) then
        return "%2v | %p%%"
    end
    return '%2v|%-2{virtcol("$") - 1} %3p%%'
end

statusline.setup({
    use_icons = true,
    content = {
        active = function()
            local mode, mode_hl = statusline.section_mode({ trunc_width = 120 })
            local git = statusline.section_git({ trunc_width = 40 })
            local diff = statusline.section_diff({ trunc_width = 75 })
            local diagnostics =
                statusline.section_diagnostics({ trunc_width = 75 })
            local lsp = statusline.section_lsp({ trunc_width = 75 })
            -- local filename      = statusline.section_filename({ trunc_width = 140 })
            -- local fileinfo      = statusline.section_fileinfo({ trunc_width = 120 })
            -- local location      = statusline.section_location({ trunc_width = 75 })
            local location = location_in_percent()
            local search = statusline.section_searchcount({ trunc_width = 75 })

            -- Example of a custom boolean-option section (see the docs snippet)
            -- local spell = vim.wo.spell and (statusline.is_truncated(120) and 'S' or 'SPELL') or ''

            return statusline.combine_groups({
                { hl = mode_hl, strings = { mode } },
                {
                    hl = "MiniStatuslineDevinfo",
                    strings = { git, diff, diagnostics, lsp },
                },
                "%<", -- general truncate point
                -- { hl = 'MiniStatuslineFilename', strings = { filename } },
                "%=", -- end of left alignment
                -- { hl = 'MiniStatuslineFileinfo', strings = { spell, fileinfo } },
                {
                    hl = mode_hl,
                    strings = { search, location },
                },
            })
        end,
        -- inactive = nil uses the default inactive content
    },
})
