-- Started by init.lua; after editing run: pkill -f 'links\.lua --all' && rex config reload
local home = os.getenv("HOME")
local terminal = "com.superlogical.terminal"
local env = {
    PATH = home .. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS:/opt/homebrew/bin:/usr/bin:/bin",
}

local function foreground(block_id)
    local p = rex.block.call(terminal, "process", { block_id = block_id })
    return p and p.foreground
end

local function editors()
    local lines = {}
    for _, w in ipairs(rex.session.view{}.windows) do
        for _, l in ipairs(w.layers) do
            for _, b in ipairs(l.blocks) do
                local fg = b.creator_name == terminal and foreground(b.block_id)
                if fg and (fg.name == "nvim" or fg.name == "vim" or fg.name == "vi") then
                    lines[#lines + 1] = b.block_id .. "\t" .. fg.cwd
                end
            end
        end
    end
    return table.concat(lines, "\n")
end

local function run(script, arg)
    rex.exec({ home .. "/utils/" .. script, arg }, { env = env })
end

local function opened(ctx, ev)
    local text = ev.text and ev.text:match("^%s*(.-)%s*$")
    if not text or text == "" or text:find("%s") then return end

    if text:match("^@?[A-Z][A-Z0-9]+%-%d+$") then return run("open-linear", text) end
    if rex.args.remote then return end

    local fg = foreground(ctx.block_id)
    if not fg then return end
    env.REX_LINK_CWD = fg.cwd

    if text:match("^%d+$") then
        local screen = rex.block.call(terminal, "format", { block_id = ctx.block_id })
        if screen and screen.content:find("#" .. text .. "%f[%D]") then text = "#" .. text end
    end
    if text:match("^#%d+$") or (text:match("^[0-9a-f]+$") and #text >= 7 and #text <= 40) then
        return run("open-github", text)
    end
    if text:find("/") or text:match("%.%w+") then
        env.REX_LINK_BLOCK = ctx.block_id
        env.REX_LINK_EDITORS = editors()
        run("tmux/tmux-smart-edit", text)
    end
end

-- programs that own the mouse (claude, nvim) copy the selection themselves
rex.on("terminal.selection_copied", opened)
rex.on("terminal.clipboard_written", opened)
