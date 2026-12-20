-- Universal abbreviations
-- check them with the command `:iabbrev`
-- Use <C-k> for digraphs, `:digraphs`

-- "ia" mode is abbreviations in insert mode
-- This triggers after you hit SPACE
-- File specific abbreviations are at ~/.config/nvim/after/ftplugin dir
local words = {
    emg = "tomas.torday@gmail.com",
    emm = "tomas.torday@medicyt.sk",
    ff1 = "{{{1", -- fold marker
    ff2 = "{{{2", -- fold marker
    ff3 = "{{{3", -- fold marker
}

for abbr, expansion in pairs(words) do
    vim.keymap.set("ia", abbr, expansion)
end
