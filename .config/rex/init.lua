-- Selecting a Linear id, #PR, commit hash or path opens it (~/.config/rex/links.lua)
local rex_bin = os.getenv("HOME") .. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
local links = os.getenv("HOME") .. "/.config/rex/links.lua"
if not rex.exec({ "pgrep", "-qf", "rex do .*links\\.lua --all$" }).ok then
    rex.exec.start({ rex_bin, "do", links, "--all" }, { detach = true })
end
if not rex.exec({ "pgrep", "-qf", "rex -S kel do .*links\\.lua --all remote=true" }).ok then
    rex.exec.start({ rex_bin, "-S", "kel", "do", links, "--all", "remote=true" }, { detach = true })
end


-- Set your preferred leader key ("ctrl+b" or "ctrl+a")
local prefix = "ctrl+b"

local function leader(key)
  return prefix .. ">" .. key
end

-- Tabs (Windows in tmux)
rex.bind(leader("c"), "client.tab.new")
rex.bind(leader("n"), "client.tab.next")
rex.bind(leader("p"), "client.tab.previous")
rex.bind(leader("x"), "client.close")
rex.bind(leader("6"), "client.navigate.back")
rex.bind(leader("ctrl+6"), "client.navigate.back")
rex.bind(leader("shift+6"), "client.navigate.back") -- ^

-- Panes (Note: Rex uses unshifted key names like shift+5 for %)
rex.bind(leader("shift+5"), "pane.split", { direction = "right" }) -- %
rex.bind(leader("shift+'"), "pane.split", { direction = "down" })  -- "
rex.bind(leader("z"), "pane.zoom")

-- Pane Navigation (Vim-style)
rex.bind(leader("h"), "pane.focus", { direction = "left" })
rex.bind(leader("j"), "pane.focus", { direction = "down" })
rex.bind(leader("k"), "pane.focus", { direction = "up" })
rex.bind(leader("l"), "pane.focus", { direction = "right" })

-- Pass literal leader key to the terminal (press twice)
rex.bind(leader(prefix), "pane.send_key", { key = prefix })

rex.bind(leader("="), "pane.balance")
