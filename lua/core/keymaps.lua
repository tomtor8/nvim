local k = vim.keymap
local notify = require("user.notify-floating").notify_floating

-- Insert mode {{{1

-- JK to escape {{{2
k.set(
    "i",
    "jk",
    "<Esc>",
    { desc = "Exit to Normal Mode", noremap = true, silent = true }
)

-- Path completion {{{2
-- Instead of C+x and C+f for path autocomplete
-- This makes the completion menu stay open or re-trigger easily
-- k.set("i", "<C-f>", "<C-x><C-f>", { desc = "Path completion" })

-- Normal mode {{{1
-- Toggle cmdheight between 0 and 1 {{{2
vim.keymap.set("n", "<leader>h", function()
    if vim.o.cmdheight == 0 then
        vim.o.cmdheight = 1
        notify("Command Line: ON", "Info")
    else
        vim.opt.cmdheight = 0
        notify("Command Line: OFF", "Info")
    end
end, { desc = "Toggle cmdheight" })

-- Toggle typewriter mode {{{2
vim.keymap.set("n", "<leader>tm", function()
    if vim.o.scrolloff == 999 then
        vim.o.scrolloff = 5
        notify("Typewriter Mode: OFF", "Info")
    else
        vim.opt.scrolloff = 999
        notify("Typewriter Mode: ON", "Info")
    end
end, { desc = "Toggle typewriter mode" })

-- Toggle Git Diff mode overlay
k.set("n", "<leader>td", function()
    vim.cmd("lua MiniDiff.toggle_overlay()")
end, { desc = "Toggle Git Diff Mode Overlay" })

-- Show full error message in floating window {{{2
k.set(
    "n",
    "<leader>d",
    vim.diagnostic.open_float,
    { desc = "Show diagnostic error messages" }
)

-- Quickfix list {{{2
-- List all errors in the project
k.set(
    "n",
    "<leader>q",
    vim.diagnostic.setqflist,
    { desc = "Open diagnostic [Q]uickfix list" }
)

-- Open & Close terminal {{{2
k.set("n", "<leader>tt", function()
    vim.cmd("split | term")
    vim.cmd("resize 10")
    vim.cmd("startinsert")
end, { desc = "Toggle Terminal" })

-- Make exiting Terminal mode easier (Esc to return to Normal mode in term)
k.set("t", "<Esc>", [[<C-\><C-n>]], { desc = "Exit terminal mode" })

-- Toggle invisible characters (list mode) {{{2
k.set("n", "<leader>i", "<cmd>set list!<CR>", { silent = true })

-- Toggle relativenumbers {{{2
vim.keymap.set("n", "<leader>tr", function()
    vim.o.relativenumber = not vim.o.relativenumber
    -- Optional feedback (uses your existing message clearing logic)
    local status = vim.o.relativenumber and "Enabled" or "Disabled"
    notify(string.format("Status: %s", status), "Relative Numbers")
    -- vim.api.nvim_echo({ { "Relative Number: " .. status, "None" } }, false, {})
end, { silent = true, desc = "Toggle Relative Line Numbers" })

-- Toggle wrap and linebreak {{{2
k.set("n", "<leader>tw", function()
    -- Toggle both options
    vim.o.wrap = not vim.o.wrap
    vim.o.linebreak = not vim.o.linebreak
    local status = vim.o.wrap and "Enabled" or "Disabled"
    notify(string.format("Status: %s", status), "Wrap/Linebreak")
    -- vim.api.nvim_echo({ { "Wrap/Linebreak: " .. status, "None" } }, false, {})
end, { silent = true, desc = "Toggle visual line wrapping and line breaking" })

-- Open MiniFiles {{{2
k.set(
    "n",
    "<leader>e",
    "<cmd>lua MiniFiles.open()<CR>",
    { desc = "Open File Explorer" }
)

-- Motions & Jumps {{{2
-- Line jumps {{{3
k.set("n", "gh", "^", { desc = "Move to start of line", silent = true })
k.set("n", "gl", "$", { desc = "Move to end of line", silent = true })
-- Diagnostic jumps {{{3
vim.diagnostic.config({
    jump = {
        on_jump = function(diagnostic, bufnr)
            if not diagnostic then
                return
            end
            vim.diagnostic.open_float({
                bufnr = bufnr,
                scope = "cursor",
                focus = false,
            })
        end,
    },
})

vim.keymap.set("n", "[d", function()
    vim.diagnostic.jump({ count = -1 })
end, { desc = "Go to previous diagnostic" })
vim.keymap.set("n", "]d", function()
    vim.diagnostic.jump({ count = 1 })
end, { desc = "Go to next diagnostic" })

-- Clear highlights {{{2
k.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear highlights" })

-- Buffers {{{2
-- Navigate buffers using Shift + h/l
-- :bnext and :bprevious are the built-in commands for this
k.set("n", "L", "<cmd>bnext<CR>", { desc = "Next buffer", silent = true })
k.set(
    "n",
    "H",
    "<cmd>bprevious<CR>",
    { desc = "Previous buffer", silent = true }
)
-- Close the current buffer
k.set(
    "n",
    "<leader>x",
    "<cmd>bdelete<CR>",
    { desc = "Close buffer", silent = true }
)

-- Search & Substitute {{{2

-- Find files with :Pick files
k.set("n", "<leader>ff", "<cmd>Pick files<CR>", { desc = "Pick files in cwd" })
k.set("n", "<leader>fo", "<cmd>Pick old files<CR>", { desc = "Pick old files" })
k.set(
    "n",
    "<leader>fh",
    "<cmd>Pick explorer cwd='/home/tom'<CR>",
    { desc = "Explore Home" }
)
k.set(
    "n",
    "<leader>fn",
    "<cmd>Pick explorer cwd='/home/tom/Documents/notes'<CR>",
    { desc = "Explore Notes" }
)
k.set(
    "n",
    "<leader>fD",
    "<cmd>Pick explorer cwd='/home/tom/Documents'<CR>",
    { desc = "Explore Documents" }
)
k.set(
    "n",
    "<leader>fc",
    "<cmd>Pick explorer cwd='/home/tom/.config'<CR>",
    { desc = "Explore Configs" }
)
k.set(
    "n",
    "<leader>fp",
    "<cmd>Pick explorer cwd='/home/tom/Projects'<CR>",
    { desc = "Explore Projects" }
)
k.set(
    "n",
    "<leader>fd",
    "<cmd>Pick explorer cwd='/home/tom/.local/share/dotfiles'<CR>",
    { desc = "Explore Dotfiles" }
)
k.set(
    "n",
    "<leader>fs",
    "<cmd>Pick explorer cwd='/home/tom/.local/share/snippets'<CR>",
    { desc = "Explore Snippets" }
)
k.set(
    "n",
    "<leader>fr",
    "<cmd>Pick grep_live<CR>",
    { desc = "Grep files with Pick" }
)

-- Substitute in very magic mode
k.set("n", "<C-s>", [[:%s/\v]], { desc = "Substitute in very magic mode" })
k.set("v", "<C-s>", [[:s/\v]], { desc = "Substitute in very magic mode" })

-- Keep search results centered
k.set("n", "n", "nzzzv", { desc = "Next search match (centered)" })
k.set("n", "N", "Nzzzv", { desc = "Previous search match (centered)" })

-- Start search in "very magic" mode
k.set("n", "/", [[/\v]])
k.set("n", "?", [[?\v]])
k.set("v", "/", [[/\v]])

-- Search and replace word under cursor
k.set(
    "n",
    "<leader>s",
    [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gIc<Left><Left><Left><Left>]],
    { desc = "Search and replace word under cursor" }
)

-- System clipboard {{{2
k.set("n", "YY", "<cmd>%y+<CR>", { desc = "Yank entire document to clipboard" })

-- Toggle conceallevel in markdown {{{1

-- Visual mode {{{1
-- Move text up and down in Visual Mode {{{2
k.set("v", "J", "<cmd>m '>+1<CR>gv=gv", { desc = "Move block down" })
k.set("v", "K", "<cmd>m '<-2<CR>gv=gv", { desc = "Move block up" })

-- Stay in visual mode while indenting {{{2
k.set("v", "<", "<gv")
k.set("v", ">", ">gv")

-- Visual mode excluding select mode {{{2
-- Paste without losing the original yank
k.set("x", "<leader>p", [["_dP]])
