# Neovim dotfiles

My personal neovim configuration.

## Plugins

Managed by `vim.pack`.

## Custom Color Schemes

Create ~/.config/nvim/lua/local-settings.lua:

```lua
return {
    -- themes are located at nvim/colors
    theme = "ayu-dark"
}
```

The `local-settings.lua` file must be ignored by git (see `.gitignore`).

## Tree Sitter Manger Setup

[GitHub page](https://github.com/romus204/tree-sitter-manager.nvim)

Install treesitter cli and a C compiler:

```bash
sudo pacman -S tree-sitter-cli
sudo pacman -S base-devel
```

## Bufferline User Guide

A plugin-free tabline that shows Neovim's listed buffers as clickable tabs.

### What it shows

- One tab per listed buffer (`:ls`). Help, quickfix and terminal buffers are not shown.
- The active buffer uses `TabLineSel`, the others use `TabLine`.
- Unnamed buffers appear as `[No Name]`.
- A `󰰐` after the name marks a buffer with unsaved changes.
- If two buffers share a file name, the parent directory is added
  (`lua/init.lua` vs `plugin/init.lua`).
- `󰇘` at the left or right edge means more buffers are hidden in that
  direction. The visible range is recalculated around the current buffer
  each time you switch.

### Mouse

| Mouse Actions | Touchpad Actions | Result                                                |
| ------------- | ---------------- | ----------------------------------------------------- |
| Left click    | One finger tap   | Switch to that buffer                                 |
| Middle click  | Three finger tap | Close all other buffers (modified ones are kept)      |
| Right click   | Two finger tap   | Close that buffer (refuses if it has unsaved changes) |

Neither close action discards unsaved work. Middle click skips modified
buffers silently, and right click shows a warning instead of closing.
Middle click does not switch buffers: if you click a tab that isn't the
current one, Neovim moves you to a remaining buffer when the current one
is closed.

### Keyboard

| Key       | Result                            |
| --------- | --------------------------------- |
| `Shift+H` | Switch to the buffer on the left  |
| `Shift+L` | Switch to the buffer on the right |

These mappings call `:bprevious` and `:bnext`, which follow the same order as the tabs:

```lua
vim.keymap.set("n", "<S-h>", "<cmd>bprevious<cr>")
vim.keymap.set("n", "<S-l>", "<cmd>bnext<cr>")
```

Other useful commands: `:buffer N`, `:bdelete`.

### Settings

- `vim.o.showtabline = 2` always shows the bar. Use `0` to hide it,
  or `1` to show it only when there are several tab pages.
- `indicator` (top of the file) is the overflow marker.

### Highlight groups

Define these in your colors module:
`TabLine`, `TabLineSel`, `TabLineFill`, and the custom `TabSeparator`
(used for the `│` between tabs).

### Requirements

- Neovim 0.10+
- A Nerd Font for the `󰰐` and `󰇘` glyphs
