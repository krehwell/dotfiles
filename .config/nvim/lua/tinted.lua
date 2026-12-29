-- Palette for the no-distraction colorscheme, read from the active terminal theme
-- (the symlink config.fish switches). Falls back to default-dark hexes.

local M = {}

-- token -> { ANSI slot, fallback }
local slots = {
    base00 = { 0, "#181818" }, -- background
    base01 = { 18, "#282828" }, -- lighter bg (cursorline)
    base02 = { 19, "#383838" }, -- selection bg
    base03 = { 8, "#585858" }, -- borders, invisibles
    base04 = { 20, "#b8b8b8" }, -- dark foreground (comments)
    base05 = { 7, "#d8d8d8" }, -- foreground
}

function M.load()
    local script = vim.fn.expand("~/.config/tinted-shell/base16_shell_theme")
    local c = {} -- ANSI slot -> "#rrggbb"
    if vim.fn.filereadable(script) == 1 then
        for line in io.lines(script) do
            local n, r, g, b = line:match('^color(%d+)="(%x%x)/(%x%x)/(%x%x)"')
            if n then c[tonumber(n)] = "#" .. r .. g .. b end
        end
    end
    local p = { ansi = c }
    for token, slot in pairs(slots) do
        p[token] = c[slot[1]] or slot[2]
    end
    return p
end

-- Mix two "#rrggbb" colors: f=0 gives a, f=1 gives b. Used to derive shades
-- between palette slots (e.g. illuminate bg between cursorline and selection).
function M.mix(a, b, f)
    local out = "#"
    for i = 2, 6, 2 do
        local ca = tonumber(a:sub(i, i + 1), 16)
        local cb = tonumber(b:sub(i, i + 1), 16)
        out = out .. string.format("%02x", math.floor(ca + (cb - ca) * f + 0.5))
    end
    return out
end

-- Scale a "#rrggbb" toward black. Used to derive a bar bg that's darker than
-- the theme background (works for dark and light schemes alike).
function M.darken(hex, f)
    local r = math.floor(tonumber(hex:sub(2, 3), 16) * f)
    local g = math.floor(tonumber(hex:sub(4, 5), 16) * f)
    local b = math.floor(tonumber(hex:sub(6, 7), 16) * f)
    return string.format("#%02x%02x%02x", r, g, b)
end

-- Keep Neovim's built-in `:terminal` and any terminal-color consumers on the
-- same 16-color palette the rest of the stack uses.
function M.terminal_colors(p)
    for i = 0, 15 do
        if p.ansi[i] then vim.g["terminal_color_" .. i] = p.ansi[i] end
    end
end

return M
