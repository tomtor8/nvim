-- Statusline {{{1
-- Requires Neovim 0.12+ (vim.text.diff, vim.diagnostic.status) and git in $PATH.
-- Highlight groups StatusNormal/Insert/Visual/Command/Replace, StatusGit and
-- StatusLspName are expected to be defined in your colorscheme or config.

-- Git branch (cached per buffer) {{{1
local function read_first_line(path)
    local f = io.open(path, "r")
    if not f then
        return nil
    end
    local line = f:read("*l")
    f:close()
    return line
end

local function resolve_git_dir(root)
    local dot_git = root .. "/.git"
    local stat = vim.uv.fs_stat(dot_git)
    if not stat then
        return nil
    end
    if stat.type == "directory" then
        return dot_git
    end
    -- Worktrees and submodules: .git is a file containing "gitdir: <path>"
    local line = read_first_line(dot_git)
    local gitdir = line and line:match("^gitdir:%s*(.+)$")
    if not gitdir then
        return nil
    end
    if not (gitdir:match("^/") or gitdir:match("^%a:[/\\]")) then
        gitdir = root .. "/" .. gitdir
    end
    return gitdir
end

local function read_branch(bufnr)
    local name = vim.api.nvim_buf_get_name(bufnr)
    local start = name ~= "" and vim.fs.dirname(name) or vim.fn.getcwd()
    local root = vim.fs.root(start, ".git")
    if not root then
        return ""
    end
    local git_dir = resolve_git_dir(root)
    if not git_dir then
        return ""
    end
    local head = read_first_line(git_dir .. "/HEAD")
    if not head then
        return ""
    end
    local branch = head:match("^ref: refs/heads/(.+)$")
    if branch then
        return branch
    end
    -- Detached HEAD: show the short hash
    if head:match("^%x+$") then
        return head:sub(1, 7)
    end
    return ""
end

local function refresh_git_branch(bufnr)
    bufnr = bufnr or vim.api.nvim_get_current_buf()
    if not vim.api.nvim_buf_is_valid(bufnr) then
        return
    end
    vim.b[bufnr].git_branch_cache = read_branch(bufnr)
end

local function get_git_status(bufnr)
    local branch = vim.b[bufnr].git_branch_cache
    if branch == nil then
        -- First draw before any autocmd fired
        refresh_git_branch(bufnr)
        branch = vim.b[bufnr].git_branch_cache
    end
    if not branch or branch == "" then
        return ""
    end
    branch = branch:gsub("%%", "%%%%") -- escape % for the statusline
    return string.format(" %%#StatusGit# %s%%#StatusLine# ", branch)
end

-- Git diff stats (no plugins) {{{1
local diff_state = {} -- [bufnr] = { base = string, added = n, changed = n, removed = n }
local diff_timers = {} -- [bufnr] = uv timer
local MAX_LINES = 20000

local function set_diff_highlights()
    local sl = vim.api.nvim_get_hl(0, { name = "StatusLine", link = false })
    local function def(name, source, fallback)
        local src = vim.api.nvim_get_hl(0, { name = source, link = false })
        vim.api.nvim_set_hl(0, name, { fg = src.fg or fallback, bg = sl.bg })
    end
    def("StatusGitAdd", "Added", 0x98c379)
    def("StatusGitChange", "Changed", 0xe5c07b)
    def("StatusGitRemove", "Removed", 0xe06c75)
end

set_diff_highlights()

local function compute_stats(bufnr)
    local st = diff_state[bufnr]
    if not st or not vim.api.nvim_buf_is_valid(bufnr) then
        return
    end
    if vim.api.nvim_buf_line_count(bufnr) > MAX_LINES then
        st.added, st.changed, st.removed = 0, 0, 0
        return
    end

    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
    local text = table.concat(lines, "\n") .. "\n"
    ---@type integer[][]
    local hunks = vim.text.diff(st.base, text, { result_type = "indices" }) --[[@as integer[][] ]]

    local added, changed, removed = 0, 0, 0
    for _, h in ipairs(hunks) do
        local count_a, count_b = h[2], h[4]
        if count_a == 0 then
            added = added + count_b
        elseif count_b == 0 then
            removed = removed + count_a
        else
            changed = changed + math.min(count_a, count_b)
            added = added + math.max(count_b - count_a, 0)
            removed = removed + math.max(count_a - count_b, 0)
        end
    end
    st.added, st.changed, st.removed = added, changed, removed
end

local function schedule_compute(bufnr)
    if not diff_state[bufnr] then
        return
    end

    local timer = diff_timers[bufnr]
    if not timer then
        timer = vim.uv.new_timer()
        if not timer then
            return -- handle allocation failed; skip this update
        end
        diff_timers[bufnr] = timer
    end

    timer:stop()
    timer:start(
        150,
        0,
        vim.schedule_wrap(function()
            compute_stats(bufnr)
            vim.cmd.redrawstatus()
        end)
    )
end

-- Fetch the index version of the file (what `git diff` compares against)
local function load_base(bufnr)
    bufnr = bufnr or vim.api.nvim_get_current_buf()
    if not vim.api.nvim_buf_is_valid(bufnr) or vim.bo[bufnr].buftype ~= "" then
        return
    end
    local name = vim.api.nvim_buf_get_name(bufnr)
    if name == "" or not vim.uv.fs_stat(name) then
        diff_state[bufnr] = nil
        return
    end

    local cmd = {
        "git",
        "-C",
        vim.fs.dirname(name),
        "show",
        ":./" .. vim.fs.basename(name), -- use "HEAD:./" to diff against the last commit
    }
    local ok = pcall(vim.system, cmd, { text = true }, function(res)
        vim.schedule(function()
            if not vim.api.nvim_buf_is_valid(bufnr) then
                return
            end
            if res.code ~= 0 then
                -- Untracked file, not a repo, or not in the index
                diff_state[bufnr] = nil
            else
                diff_state[bufnr] =
                    { base = res.stdout, added = 0, changed = 0, removed = 0 }
                compute_stats(bufnr)
            end
            vim.cmd.redrawstatus()
        end)
    end)
    if not ok then
        diff_state[bufnr] = nil -- git not installed
    end
end

local function get_git_diff(bufnr)
    local st = diff_state[bufnr]
    if not st then
        return ""
    end

    local parts = {}
    if st.added > 0 then
        table.insert(parts, string.format("%%#StatusGitAdd#+%d", st.added))
    end
    if st.changed > 0 then
        table.insert(parts, string.format("%%#StatusGitChange#~%d", st.changed))
    end
    if st.removed > 0 then
        table.insert(parts, string.format("%%#StatusGitRemove#-%d", st.removed))
    end

    if #parts == 0 then
        return ""
    end
    return " " .. table.concat(parts, " ") .. "%#StatusLine# "
end

-- Autocmds for branch and diff {{{1
local group = vim.api.nvim_create_augroup("StatuslineGit", { clear = true })

vim.api.nvim_create_autocmd({
    "BufEnter",
    "BufWritePost",
    "FocusGained",
    "DirChanged",
    "ShellCmdPost",
    "TermClose",
}, {
    group = group,
    callback = function(args)
        refresh_git_branch(args.buf)
    end,
})

vim.api.nvim_create_autocmd({
    "BufReadPost",
    "BufEnter",
    "BufWritePost",
    "FocusGained",
    "ShellCmdPost",
    "TermClose",
}, {
    group = group,
    callback = function(args)
        load_base(args.buf)
    end,
})

vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
    group = group,
    callback = function(args)
        schedule_compute(args.buf)
    end,
})

vim.api.nvim_create_autocmd("BufWipeout", {
    group = group,
    callback = function(args)
        diff_state[args.buf] = nil
        local timer = diff_timers[args.buf]
        if timer then
            timer:stop()
            timer:close()
            diff_timers[args.buf] = nil
        end
    end,
})

vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = set_diff_highlights,
})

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
function _G.simple_statusline()
    local winid = vim.g.statusline_winid
    local bufnr = vim.api.nvim_win_get_buf(winid)

    -- Only the first character: "ic", "ix", "no", "nt", "Rc" ... map to their base mode
    local mode = vim.api.nvim_get_mode().mode
    local mode_info = mode_map[mode:sub(1, 1)] or mode_map["n"]

    local current_dir = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
    current_dir = current_dir:gsub("%%", "%%%%")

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
vim.opt.statusline = "%!v:lua.simple_statusline()"

-- Populate caches for the buffer that is already open at startup
vim.schedule(function()
    refresh_git_branch()
    load_base()
end)
