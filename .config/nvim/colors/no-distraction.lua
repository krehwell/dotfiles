-- No-distraction colorscheme: strips syntax colors, keeps structure visible.
-- Background, cursorline, winbar and comments follow the terminal theme, every syntax
-- token is flattened to `fg`. Comments stay the one distinguishable token.
-- Requires Neovim 0.12+

vim.cmd.highlight("clear")
if vim.fn.exists("syntax_on") then vim.cmd.syntax("reset") end
vim.o.termguicolors = true
vim.g.colors_name = "no-distraction"

-- "#rrggbb" per color slot of the active terminal theme (the symlink config.fish switches),
-- default-dark for the slots used below when there is none.
local c = { [0] = "#181818", [7] = "#d8d8d8", [8] = "#585858", [18] = "#282828", [19] = "#383838", [20] = "#b8b8b8" }
local theme = vim.fn.expand("~/.config/tinted-shell/base16_shell_theme")
if vim.fn.filereadable(theme) == 1 then
    for line in io.lines(theme) do
        local n, r, g, b = line:match('^color(%d+)="(%x%x)/(%x%x)/(%x%x)"')
        if n then c[tonumber(n)] = "#" .. r .. g .. b end
    end
    for i = 0, 15 do
        vim.g["terminal_color_" .. i] = c[i]
    end
end

-- f = 0 gives a, f = 1 gives b
local function mix(a, b, f)
    local out = "#"
    for i = 2, 6, 2 do
        local x, y = tonumber(a:sub(i, i + 1), 16), tonumber(b:sub(i, i + 1), 16)
        out = out .. ("%02x"):format(math.floor(x + (y - x) * f + 0.5))
    end
    return out
end

local bg, fg = c[0], c[7]
local comment = c[20] -- base03 is too dim to read
local dim = c[8] -- borders, invisibles
local cursorline, visual = c[18], c[19]
local bar = mix(bg, "#000000", 0.4) -- winbar bg, darker than the editor bg
local illuminate = mix(cursorline, visual, 0.5) -- above cursorline, below Visual

---@type table<string, vim.api.keyset.highlight>
local groups = {
    Normal = { fg = fg, bg = bg },
    NormalNC = { link = "Normal" },
    NormalFloat = { bg = "none" },
    FloatBorder = { fg = dim },

    -- Cursorline: base01 (line-highlight slot) — subtle in both dark & light.
    CursorLine = { bg = cursorline },
    CursorColumn = { link = "CursorLine" },
    CursorLineNr = { fg = fg },
    Visual = { bg = visual },

    -- Winbar / dropbar: bar bg darker than the editor background.
    WinBar = { fg = fg, bg = bar },
    WinBarNC = { fg = comment, bg = bar },

    -- Keep comments dimmed but distinguishable.
    Comment = { fg = comment, italic = true },
    DiagnosticUnnecessary = { link = "Comment" },

    -- Tabs / splits.
    TabLineSel = { link = "DiffText" },
    TabLine = { link = "Conceal" },
    TabLineFill = { link = "Conceal" },
    WinSeparator = { link = "Conceal" },

    -- Snacks picker: mirror fzf-lua's look. fzf-lua renders
    -- matches as reverse video (winopts.treesitter fzf_colors hl=-1:reverse),
    -- not via Special, so the match group must be reverse too.
    SnacksPickerDir = { fg = comment },
    SnacksPickerPathHidden = { fg = fg },
    SnacksPickerFile = { fg = fg },
    SnacksPickerMatch = { reverse = true },
    SnacksPickerListCursorLine = { link = "CursorLine" },
    SnacksPickerBorder = { fg = fg },
    SnacksPickerTitle = { fg = fg },
    SnacksPickerPrompt = { link = "Special" },
    SnacksPickerSelected = { link = "Special" },
    SnacksPickerInputSearch = { fg = fg },

    -- Illuminate.
    IlluminatedWordText = { bg = illuminate },
    IlluminatedWordRead = { bg = illuminate },
    IlluminatedWordWrite = { bg = illuminate },
}

-- Every syntax token flattened to fg, no color. Treesitter groups link to these.
local flat = "Constant String Character Number Boolean Float Operator Identifier Function Label Keyword Exception PreProc "
    .. "Include Define Macro Type StorageClass Structure Typedef Special Delimiter Statement Conditional Repeat"
for g in flat:gmatch("%S+") do
    groups[g] = { fg = fg }
end
groups["@markup.heading"] = { fg = fg }

for group, opts in pairs(groups) do
    vim.api.nvim_set_hl(0, group, opts)
end
