-- Statusline (mini.git + mini.diff) {{{1
-- Requires Neovim 0.12+ (vim.diagnostic.status), mini.git and mini.diff.
-- Highlight groups StatusNormal/Insert/Visual/Command/Replace, StatusGit and
-- StatusLspName are expected to be defined in your colors module.
-- Fallback without the mini plugins: core.statusline-standalone

-- Escape % so text can't be parsed as statusline format codes
local function esc(s)
    return (s:gsub("%%", "%%%%"))
end

-- Highlights for the diff counts (all use the Comment color) {{{1
local function set_diff_highlights()
    local sl = vim.api.nvim_get_hl(0, { name = "StatusLine", link = false })
    local src = vim.api.nvim_get_hl(0, { name = "Comment", link = false })
    local hl = { fg = src.fg or 0x7f849c, bg = sl.bg }
    for _, name in ipairs({
        "StatusGitAdd",
        "StatusGitChange",
        "StatusGitRemove",
    }) do
        vim.api.nvim_set_hl(0, name, hl)
    end
end

set_diff_highlights()

local group = vim.api.nvim_create_augroup("StatuslineMini", { clear = true })

vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = set_diff_highlights,
})

-- mini.git / mini.diff update their data asynchronously and fire these events
vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = { "MiniGitUpdated", "MiniDiffUpdated" },
    callback = function()
        vim.cmd.redrawstatus()
    end,
})

-- Git branch (mini.git) {{{1
local function get_git_status(bufnr)
    local s = vim.b[bufnr].minigit_summary
    if not s or not s.head_name then
        return ""
    end

    local name = s.head_name
    -- Detached HEAD: show the short hash
    if name == "HEAD" and s.head then
        name = s.head:sub(1, 7)
    end
    -- Merge, rebase, ... in progress
    if s.in_progress and s.in_progress ~= "" then
        name = name .. "|" .. s.in_progress
    end

    return string.format(" %%#StatusGit# %s%%#StatusLine# ", esc(name))
end

-- Git diff counts (mini.diff) {{{1
local function get_git_diff(bufnr)
    local s = vim.b[bufnr].minidiff_summary
    if not s then
        return ""
    end

    local parts = {}
    if (s.add or 0) > 0 then
        table.insert(parts, string.format("%%#StatusGitAdd#+%d", s.add))
    end
    if (s.change or 0) > 0 then
        table.insert(parts, string.format("%%#StatusGitChange#~%d", s.change))
    end
    if (s.delete or 0) > 0 then
        table.insert(parts, string.format("%%#StatusGitRemove#-%d", s.delete))
    end

    if #parts == 0 then
        return ""
    end
    return " " .. table.concat(parts, " ") .. "%#StatusLine# "
end

-- Map of mode codes to display names and highlights {{{1
local mode_map = {
    ["n"] = { name = " N ", hl = "StatusNormal" },
    ["i"] = { name = " I ", hl = "StatusInsert" },
    ["v"] = { name = " V ", hl = "StatusVisual" },
    ["V"] = { name = " V-LINE ", hl = "StatusVisual" },
    ["\22"] = { name = " V-BLOCK ", hl = "StatusVisual" },
    ["c"] = { name = " C ", hl = "StatusCommand" },
    ["R"] = { name = " R ", hl = "StatusReplace" },
    ["s"] = { name = " S ", hl = "StatusVisual" },
    ["t"] = { name = " T ", hl = "StatusCommand" },
}

-- LSP client icons {{{1
local lsp_icons = {
    lua_ls = "󰢱",
    basedpyright = "󱔎",
    filepaths_ls = "󰈔",
    html = "󰌝",
    cssls = "󰌜",
    fish_lsp = "󰈺",
    bash_ls = "󱆃",
    rust_analyzer = "󱘗",
    tombi = "",
}

local function get_lsp_status(bufnr)
    local clients = vim.lsp.get_clients({ bufnr = bufnr })
    if #clients == 0 then
        return ""
    end

    local icons = {}
    for _, client in ipairs(clients) do
        table.insert(icons, lsp_icons[client.name] or client.name)
    end

    return string.format(
        " %%#StatusLspName#%s %%#StatusLine# ",
        table.concat(icons, " ")
    )
end

-- Main statusline function {{{1
function _G.simple_statusline_mini()
    local bufnr = vim.api.nvim_win_get_buf(vim.g.statusline_winid)

    -- Only the first character: "ic", "ix", "no", "nt", "Rc" ... map to their base mode
    local mode = vim.api.nvim_get_mode().mode
    local mode_info = mode_map[mode:sub(1, 1)] or mode_map["n"]

    local current_dir = esc(vim.fn.fnamemodify(vim.fn.getcwd(), ":t"))

    local ok, s_info =
        pcall(vim.fn.searchcount, { maxcount = 999, timeout = 500 })
    local search = ""
    if
        ok
        and s_info
        and s_info.total
        and s_info.total > 0
        and vim.v.hlsearch ~= 0
    then
        search = string.format(" [%d/%d] ", s_info.current, s_info.total)
    end

    -- Native 0.12 diagnostic status
    local diags = vim.diagnostic.status()
    if diags ~= "" then
        diags = " " .. diags .. " "
    end

    local git = get_git_status(bufnr)
    local diff = get_git_diff(bufnr)
    local lsp = get_lsp_status(bufnr)

    return string.format(
        "%%#%s#%s%%#StatusLine# 󰉋 %s%s%s %%m%s %%=%s%s%%l:%%c %%#%s# %%p%%%% ",
        mode_info.hl, -- mode name background
        mode_info.name,
        current_dir,
        git,
        diff,
        search,
        diags,
        lsp,
        mode_info.hl -- percentage background
    )
end

-- Apply the status line {{{1
vim.opt.statusline = "%!v:lua.simple_statusline_mini()"
