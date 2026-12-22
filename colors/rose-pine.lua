-- 1. Clear existing highlights and set the theme name
vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
end
vim.g.colors_name = "catppuccin-mocha"

local colors = {
    bg = "#191724", -- Base
    fg = "#e0def4", -- Text
    fold = "#6e6a86", -- Muted
    panel = "#1f1d2e", -- Surface
    border = "#16141f", -- Base (non-current window)
    comment = "#908caa", -- Subtle
    gutter = "#403d52", -- Highlight Med
    non_text = "#524f67", -- Highlight High
    pmenu_fg = "#908caa", -- Subtle
    visual_bg = "#403d52", -- Highlight Med
    -- Accent Colors
    yellow = "#f6c177", -- Gold
    light_yellow = "#ebbcba", -- Rose
    orange = "#f6c177", -- Gold
    dark_orange = "#ebbcba", -- Rose
    red = "#eb6f92", -- Love
    light_red = "#ebbcba", -- Rose
    purple = "#c4a7e7", -- Iris
    lavender = "#c4a7e7", -- Iris
    blue = "#31748f", -- Pine
    cyan = "#9ccfd8", -- Foam
    green = "#95b1ac", -- Leaf
    lime = "#95b1ac", -- Leaf
    mint = "#9ccfd8", -- Foam
}

-- 3. Base Highlights (Core UI and Syntax styling)
local base_highlights = {
    Comment = { fg = colors.comment, italic = true },
    Constant = { fg = colors.orange }, -- Catppuccin uses peach/orange for constants
    CursorLine = { bg = "none" },
    CursorLineNr = { fg = colors.yellow, bold = true, italic = true },
    FixmeLabel = { fg = colors.bg, bg = colors.red, bold = true },
    FloatBorder = { fg = colors.blue, bg = "none" },
    Folded = { fg = colors.fold, bg = "none", italic = true },
    Function = { fg = colors.blue },
    LineNr = { fg = colors.gutter, italic = true },
    MiniPickMatchCurrent = { fg = colors.yellow, bg = "none", bold = true },
    NonText = { fg = colors.non_text, italic = false },
    Normal = { fg = colors.fg, bg = "none" },
    NoteLabel = { fg = colors.bg, bg = colors.cyan, bold = true },
    Pmenu = { fg = colors.pmenu_fg, bg = "none" },
    PmenuSel = { fg = colors.yellow, bg = "none", bold = true },
    Search = { fg = colors.bg, bg = colors.yellow },
    Special = { fg = colors.light_yellow },
    Statement = { fg = colors.purple, bold = true }, -- Catppuccin uses mauve for keywords
    String = { fg = colors.green },
    TabSeparator = { fg = colors.border, bg = colors.bg },
    TodoLabel = { fg = colors.bg, bg = colors.mint, bold = true },
    Visual = { bg = colors.visual_bg },

    -- Statusline components
    StatusCommand = { fg = colors.bg, bg = colors.purple, bold = true },
    StatusInsert = { fg = colors.bg, bg = colors.blue, bold = true },
    StatusError = { fg = colors.light_red, bg = "none", bold = true },
    StatusGit = { fg = colors.comment, italic = false },
    StatusLine = { fg = colors.pmenu_fg, bg = colors.panel },
    StatusLspName = { fg = colors.comment, bg = "none", italic = false },
    StatusNormal = { fg = colors.bg, bg = colors.green, bold = true }, -- Swapped lime to native green for cleaner look
    StatusReplace = { fg = colors.bg, bg = colors.light_red, bold = true },
    StatusVisual = { fg = colors.bg, bg = colors.orange, bold = true },
    StatusWarn = { fg = colors.dark_orange, bg = "none", bold = true },

    -- Tabline components
    TabLine = { fg = colors.non_text, bg = colors.bg },
    TabLineSel = { fg = colors.bg, bg = colors.yellow, bold = true },

    -- Winbar components
    WinBar = { fg = colors.pmenu_fg, bg = colors.panel, bold = true },
    WinBarNC = { fg = colors.non_text, bg = colors.panel, italic = true },

    -- Markdown highlights
    ["@markup.heading.1.markdown"] = {
        fg = colors.red,
        bg = colors.border,
        bold = true,
    },
    ["@markup.heading.2.markdown"] = {
        fg = colors.red,
        bg = colors.border,
        bold = true,
    }, -- Catppuccin scales heading colors
    ["@markup.heading.3.markdown"] = {
        fg = colors.red,
        bg = colors.border,
        bold = true,
    },
    ["@markup.heading.4.markdown"] = {
        fg = colors.red,
        bg = colors.border,
        bold = true,
    },
    ["@markup.heading.5.markdown"] = {
        fg = colors.red,
        bg = colors.border,
        bold = true,
    },
    ["@markup.heading.6.markdown"] = {
        fg = colors.red,
        bg = colors.border,
        bold = true,
    },
    ["@markup.italic"] = { fg = colors.light_yellow, italic = true },
    ["@markup.strong"] = { fg = colors.orange, bold = true },
    ["@markup.raw.markdown_inline"] = { fg = colors.purple, bg = colors.border },
    ["@markup.raw.block.markdown"] = { fg = colors.fg, bg = "none" },
    ["@markup.list.markdown"] = { fg = colors.mint },
    -- tables
    ["@markup.heading.markdown"] = { fg = colors.blue, bold = true },
    -- punctuation / dots, dashes, brackets
    ["@punctuation.special.markdown"] = { fg = colors.gutter },
    -- links, images
    ["@markup.link.markdown_inline"] = { fg = colors.lavender },
    ["@markup.link.label.markdown_inline"] = {
        fg = colors.lavender,
        underline = true,
    },
    -- todos
    ["@markup.list.unchecked.markdown"] = { fg = colors.red },
    ["@markup.list.checked.markdown"] = { fg = colors.green },
}

-- 4. Highlight Links (DRY Aliases)
local links = {
    -- Native UI links
    NormalFloat = "Normal",
    -- Plugin links (Mini.nvim)
    MiniFilesCursorLine = "MiniPickMatchCurrent",
}

-- 5. Apply Base Highlights
for group, settings in pairs(base_highlights) do
    pcall(vim.api.nvim_set_hl, 0, group, settings)
end

-- 6. Apply Links
for group, target in pairs(links) do
    pcall(vim.api.nvim_set_hl, 0, group, { link = target })
end

-- 7. Transparency Configuration
local function transparent_background()
    local groups = {
        "EndOfBuffer",
        "NormalFloat",
        "SignColumn",
        "TabLineFill",
    }
    for _, group in ipairs(groups) do
        pcall(vim.api.nvim_set_hl, 0, group, { bg = "NONE" })
    end
end

transparent_background()
