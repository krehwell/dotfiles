vim.opt.diffopt = vim.opt.diffopt + "vertical"

vim.env.GIT_OPTIONAL_LOCKS = "0"

-- vim's own ]c / [c in a diff, gitsigns everywhere else
local function jump(key, direction)
    return function()
        if vim.wo.diff then
            vim.cmd.normal({ key, bang = true })
        else
            require("gitsigns").nav_hunk(direction, { target = "all" })
        end
    end
end

return {
    { "tpope/vim-fugitive", event = "VeryLazy", cmd = { "G", "Git" } },
    { "tpope/vim-rhubarb", event = "VeryLazy" },
    {
        "esmuellert/codediff.nvim",
        cmd = "CodeDiff",
        opts = {
            explorer = { position = "bottom", focus_on_select = true, initial_focus = "modified" },
            history = { initial_focus = "modified", focus_on_select = true },
        },
    },
    {
        "lewis6991/gitsigns.nvim",
        event = "VeryLazy",

        keys = {
            {
                "gs",
                function()
                    vim.cmd("Git")
                    vim.cmd("resize " .. math.floor(vim.o.lines * 0.25))
                    vim.cmd.normal({ "5j" })
                end,
                desc = "Git: toggle status",
            },
            { "dv", ":Gvdiffsplit!<CR>", desc = "Git: open 3-way merge diff" },
            { "gp", "<cmd>Gitsigns preview_hunk<CR>", desc = "Git: preview hunk" },
            { "gu", "<cmd>Gitsigns reset_hunk<CR>", desc = "Git: reset current lines change" },
            { "]c", jump("]c", "next"), desc = "Git: jump to next line change" },
            { "[c", jump("[c", "prev"), desc = "Git: jump to prev line change" },
        },

        opts = {
            signs = {
                add = { text = "+" },
                change = { text = "~" },
                delete = { text = "_" },
                topdelete = { text = "‾" },
                changedelete = { text = "_" },
                untracked = { text = "┆" },
            },
            numhl = true,
            attach_to_untracked = true,

            current_line_blame = true,
            current_line_blame_opts = {
                delay = 650,
                virt_text_priority = 1000,
            },
        },
    },
}
