vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- FOLDING
-- Make the fold lines look more subtle
vim.opt.foldmethod = "marker"
vim.opt.foldmarker = "{{{,}}}"

function CustomFoldText()
    local level = vim.v.foldlevel
    local line = vim.fn.getline(vim.v.foldstart)
    -- Clean up: Remove comment characters (#, //, --) and markers
    local cleaned_line = line:gsub("^%s*[#/-]*%s*", "") -- Removes leading comments
    cleaned_line = cleaned_line:gsub("{{{.*", "") -- Removes marker and everything after
    cleaned_line = cleaned_line:gsub("%s*$", "") -- Trims trailing whitespace
    local indent = string.rep("  ", level - 1)
    local icon = "󰉈 " .. level
    local line_count = vim.v.foldend - vim.v.foldstart + 1
    return indent
        .. icon
        .. " │ "
        .. cleaned_line
        .. " ("
        .. line_count
        .. " lines)"
end

vim.opt.foldtext = "v:lua.CustomFoldText()"

vim.keymap.set("i", ",ff", "{{{1", { desc = "Fold marker abbreviation" })

-- LOAD CORE MODULES
require("core.options")
require("core.keymaps")
require("core.commands")
-- custom INDEPENDENT statusline
-- require("core.statusline")
-- custom statusline utilizing mini.diff and mini.git
require("core.statusline-mini")
require("core.bufferline")
require("core.autocommands")
require("core.abbreviations")
require("core.lsp")

-- require("core.greeter") -- now using mini.starter

-- machine specific colorscheme - see .gitignore for usage
-- Default theme settings
local theme = "default"

-- Check if local_settings.lua exists
local has_local, local_settings = pcall(require, "local-settings")
if has_local and local_settings.theme then
    theme = local_settings.theme
end

-- Apply the colorscheme
pcall(vim.cmd.colorscheme, theme)

-- PLUGINS
-- UPDATE all with command `:packupdate` then write the change with `:w`
-- UPDATE single plugin `:packupdate <some plugin>`
-- DELETE: `:packdel <some plugin>`
-- then run `:lua vim.pack.del({ "mini.clue", "mini.surround" })
vim.pack.add({
    "https://github.com/romus204/tree-sitter-manager.nvim",
    "https://github.com/nvim-mini/mini.nvim",
    "https://github.com/antonk52/filepaths_ls.nvim",
    "https://github.com/lukas-reineke/indent-blankline.nvim",
})
-- NOTE install tree-sitter-cli using pacman first!
-- then install language support via :TSManager<CR>
require("tree-sitter-manager").setup()
require("mini.extra").setup()
require("mini.ai").setup()
require("mini.git").setup()
require("mini.diff").setup({
    mappings = {
        apply = '',
        reset = '',
        textobject = '',
    }
})
require("mini.files").setup({
    windows = {
        max_number = 3,
        preview = true,
        width_focus = 35,
        width_nofocus = 15,
        width_preview = 40,
    },
})

require("mini.pairs").setup()
require("ibl").setup({
    scope = {
        enabled = true,
        show_start = true,
        show_end = true,
        highlight = { "Function", "Label" }, -- Uses existing theme colors
        include = {
            node_type = {
                lua = {
                    "return_statement",
                    "table_constructor",
                    "function_call",
                },
                python = {
                    "function_definition",
                    "class_definition",
                    "if_statement",
                    "for_statement",
                    "while_statement",
                },
            },
        },
    },
    exclude = {
        filetypes = {
            "markdown",
            "text",
        },
    },
})

require("mini.surround").setup()

-- mini snippets
local gen_loader = require("mini.snippets").gen_loader
require("mini.snippets").setup({
    snippets = {
        -- Load custom file with global snippets first
        gen_loader.from_file("~/.config/nvim/snippets/global.json"),
        -- Load snippets based on current language by reading files from
        -- "snippets/" subdirectories from 'runtimepath' directories.
        gen_loader.from_lang(),
    },
})

require("mini.icons").setup()

require("mini.completion").setup({
    lsp_completion = {
        source_func = "omnifunc", -- or `completefunc`
    },
})

-- Mini Pick config
local function pick_win_config()
    local height = math.floor(0.618 * vim.o.lines)
    local width = math.floor(0.618 * vim.o.columns)
    return {
        anchor = "NW",
        height = height,
        width = width,
        row = math.floor(0.5 * (vim.o.lines - height)),
        col = math.floor(0.5 * (vim.o.columns - width)),
        border = "double", -- or "rounded"
    }
end

require("mini.pick").setup({
    window = {
        config = pick_win_config,
    },
})

require("plugins.mini-clue") -- setup in `nvim/lua/plugins`
require("plugins.mini-starter") -- setup in `nvim/lua/plugins`

-- vim: set foldmethod=manual:
