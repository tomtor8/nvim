local a = vim.api

-- Escape % so file names can't be parsed as statusline format codes
local function esc(s)
    return (s:gsub("%%", "%%%%"))
end

-- Bufferline {{{1
local last_listed = nil -- last listed buffer that was current (anchor while in help, terminal, ...)
local indicator = " 󰇘 "

-- Close a buffer, turning :bdelete errors (e.g. unsaved changes) into a warning
local function close_buffer(bufnr)
    local ok, err = pcall(function()
        vim.cmd.bdelete({ args = { tostring(bufnr) } })
    end)
    if not ok then
        vim.notify(tostring(err), vim.log.levels.WARN)
    end
end

-- The click handler must be global (_G) to be visible to the tabline
function _G.switch_buffer_click(bufnr, _, button, _)
    if not a.nvim_buf_is_valid(bufnr) then
        return
    end
    -- left mouse click or one finger touchpad tap
    if button == "l" then
        a.nvim_set_current_buf(bufnr)
        -- middle mouse click or three finger touchpad tap
    elseif button == "m" then
        -- Close all other listed buffers; modified ones are kept
        for _, b in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
            if b.bufnr ~= bufnr and b.changed == 0 then
                pcall(function()
                    vim.cmd.bdelete({ args = { tostring(b.bufnr) } })
                end)
            end
        end
        -- right mouse click or two finger touchpad tap
    elseif button == "r" then
        close_buffer(bufnr)
    end
end

local function build_labels(bufs)
    local bases, base_count = {}, {}
    for i, buf in ipairs(bufs) do
        local base = buf.name ~= "" and vim.fs.basename(buf.name) or "[No Name]"
        bases[i] = base
        base_count[base] = (base_count[base] or 0) + 1
    end

    local labels = {}
    for i, buf in ipairs(bufs) do
        local name = bases[i]
        -- Disambiguate identical file names with the parent directory
        if buf.name ~= "" and base_count[name] > 1 then
            name = vim.fs.basename(vim.fs.dirname(buf.name)) .. "/" .. name
        end
        local modified = buf.changed == 1 and " 󰰐" or ""
        labels[i] = " " .. name .. modified .. " "
    end
    return labels
end

function _G.simple_bufferline()
    local bufs = vim.fn.getbufinfo({ buflisted = 1 })
    if #bufs == 0 then
        return "%#TabLineFill#"
    end

    local cur_buf = a.nvim_get_current_buf()
    local cur_idx

    for i, buf in ipairs(bufs) do
        if buf.bufnr == cur_buf then
            cur_idx = i
            last_listed = cur_buf
            break
        end
    end
    if not cur_idx then
        -- Current buffer is unlisted: keep the view around the last listed one
        for i, buf in ipairs(bufs) do
            if buf.bufnr == last_listed then
                cur_idx = i
                break
            end
        end
    end
    cur_idx = cur_idx or 1

    local labels = build_labels(bufs)
    local widths = {}
    for i, label in ipairs(labels) do
        widths[i] = a.nvim_strwidth(label) + 1 -- +1 for the separator
    end

    -- Reserve room for both overflow indicators
    local available = vim.o.columns - 2 * a.nvim_strwidth(indicator)
    local start_idx, end_idx = cur_idx, cur_idx
    local current_width = widths[cur_idx]

    -- Expand the visible window left and right of the current buffer
    while true do
        local expanded = false
        if
            start_idx > 1
            and current_width + widths[start_idx - 1] < available
        then
            start_idx = start_idx - 1
            current_width = current_width + widths[start_idx]
            expanded = true
        end
        if
            end_idx < #bufs
            and current_width + widths[end_idx + 1] < available
        then
            end_idx = end_idx + 1
            current_width = current_width + widths[end_idx]
            expanded = true
        end
        if not expanded then
            break
        end
    end

    local parts = {}
    if start_idx > 1 then
        parts[#parts + 1] = "%#TabLine#" .. indicator
    end

    for i = start_idx, end_idx do
        local buf = bufs[i]
        local hl = buf.bufnr == cur_buf and "%#TabLineSel#" or "%#TabLine#"
        parts[#parts + 1] = string.format(
            "%s%%%d@v:lua.switch_buffer_click@%s%%X",
            hl,
            buf.bufnr,
            esc(labels[i])
        )
        if i < end_idx then
            parts[#parts + 1] = "%#TabSeparator#│"
        end
    end

    if end_idx < #bufs then
        parts[#parts + 1] = "%#TabLine#" .. indicator
    end

    parts[#parts + 1] = "%#TabLineFill#"
    return table.concat(parts)
end

vim.o.tabline = "%!v:lua.simple_bufferline()"
vim.o.showtabline = 2 -- set to 0 to disable

-- Winbar {{{1
function _G.simple_winbar()
    local winid = vim.g.statusline_winid or 0
    local bufnr = a.nvim_win_get_buf(winid)
    local file_path = a.nvim_buf_get_name(bufnr)

    if vim.bo[bufnr].buftype ~= "" or file_path == "" then
        return ""
    end

    local is_active = (winid == a.nvim_get_current_win())
    local hl = is_active and "%#WinBar#" or "%#WinBarNC#"
    local icon = is_active and "󰈈 " or "󰈉 "

    -- ":~" replaces $HOME correctly; use ":~:." to show paths relative to the cwd
    local display_path = vim.fn.fnamemodify(file_path, ":~")

    return string.format("%%=%s%s %s ", hl, icon, esc(display_path))
end

-- Set the winbar per window, so special windows don't reserve an empty row.
-- Note: 'winbar' is NOT set globally.
vim.api.nvim_create_autocmd({ "BufWinEnter", "BufFilePost" }, {
    group = vim.api.nvim_create_augroup("SimpleWinbar", { clear = true }),
    callback = function(args)
        local win = a.nvim_get_current_win()
        if a.nvim_win_get_config(win).relative ~= "" then
            return -- skip floating windows
        end
        local show = vim.bo[args.buf].buftype == ""
            and a.nvim_buf_get_name(args.buf) ~= ""
        vim.wo[win].winbar = show and "%!v:lua.simple_winbar()" or ""
    end,
})
