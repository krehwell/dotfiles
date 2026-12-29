local detail = false

function _G.get_oil_winbar()
    local dir = require("oil").get_current_dir()
    if not dir then return vim.api.nvim_buf_get_name(0) end -- e.g. over ssh
    local cwd = vim.fn.getcwd()
    return dir == cwd .. "/" and vim.fn.fnamemodify(cwd, ":~") or vim.fn.fnamemodify(dir, ":~:.")
end

-- copy current oil dir as "@<relative path>"
local function oil_copy_relative_dir()
    local oil = require("oil")
    local dir = oil.get_current_dir()
    local relative = vim.fn.fnamemodify(dir, ":.")
    vim.fn.setreg("+", "@" .. relative .. " ")
    vim.notify("Copied relative dir: " .. relative)
end

-- clear the search highlight first, close oil when there is none
local function oil_escape()
    if vim.v.hlsearch == 1 and (vim.fn.searchcount().total or 0) > 0 then
        vim.cmd("noh")
    else
        require("oil").close()
    end
end

-- toggle extra file detail columns
local function oil_toggle_detail()
    detail = not detail
    require("oil").set_columns(detail and { "icon", "permissions", "size", "mtime" } or { "icon" })
end

-- open oil, step one entry in `motion` ("j"/"k"), then open that file
local function oil_step(motion)
    return function()
        local oil = require("oil")
        oil.open(nil, {}, function()
            vim.schedule(function()
                vim.cmd("normal! " .. motion)

                local entry = oil.get_cursor_entry()
                -- landed on "../" or a directory: step back so we open a real file
                if not entry or entry.name == ".." or entry.type == "directory" then
                    vim.cmd("normal! " .. (motion == "j" and "k" or "j"))
                end

                oil.select()
            end)
        end)
    end
end

return {
    "stevearc/oil.nvim",
    lazy = false,
    ---@module 'oil'
    ---@type oil.SetupOpts
    opts = {
        lsp_file_methods = { enabled = true, timeout_ms = 10000, autosave_changes = true },

        watch_for_changes = true,

        view_options = {
            show_hidden = true,
        },

        delete_to_trash = true,

        keymaps = {
            ["<C-h>"] = { "actions.parent" },
            ["<C-l>"] = { "actions.select" },
            ["<Esc>"] = { oil_escape, mode = "n" },
            ["<C-[>"] = { oil_escape, mode = "n" },
            ["<C-c>"] = false,
            ["<C-p>"] = false,
            ["y%"] = oil_copy_relative_dir,
            ["<C-b>"] = { desc = "Toggle file detail view", callback = oil_toggle_detail },
        },

        skip_confirm_for_simple_edits = true,
        prompt_save_on_select_new_entry = false,
        win_options = { winbar = "%!v:lua.get_oil_winbar()" },
    },
    keys = {
        { "]f", oil_step("j"), desc = "Open next file in Oil" },
        { "[f", oil_step("k"), desc = "Open prev file in Oil" },
        {
            "<C-b>",
            function() require("oil").open() end,
            desc = "Toggle file explorer (oil.nvim)",
            silent = true,
        },
    },
}
