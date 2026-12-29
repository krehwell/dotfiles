-- BEAUTIFY
return {
    {
        "nvim-mini/mini.icons",
        priority = 1000,
        config = function()
            require("mini.icons").setup()
            vim.cmd([[ colorscheme no-distraction ]])
        end,
    },
    {
        "j-hui/fidget.nvim",
        event = "LspAttach",
        opts = { notification = { window = { winblend = 0 } } },
    },
}
