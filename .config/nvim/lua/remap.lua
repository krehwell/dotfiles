vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

--- BASIC MAPPING
vim.keymap.set("n", "<Leader>-", ":vertical resize -23<CR>")
vim.keymap.set("n", "<Leader>=", ":vertical resize +23<CR>")
vim.keymap.set({ "i", "s", "n" }, "<esc>", function()
    vim.cmd("noh")
    return "<esc>"
end, { desc = "Escape, clear hlsearch, and stop snippet session", expr = true })

----- EDITING
vim.keymap.set("v", "$", "$<left>")
vim.keymap.set("v", "w", "e")
vim.keymap.set({ "n", "v" }, "0", function()
    local first_non_blank = vim.fn.match(vim.fn.getline("."), "\\S") + 1
    if vim.fn.col(".") == first_non_blank then
        return "0"
    else
        return "^zH"
    end
end, { expr = true, desc = "Smart zero: toggle between ^ and 0" })
vim.keymap.set("v", "<C-c>", '"+y')
vim.keymap.set("n", "<leader>u", require("undotree").open)

----- CD TO CURRENT BUFFER's DIR | lcd -> for cding the current buffer only to the current dir
vim.keymap.set("n", "<leader><CR>", ":cd %:p:h<CR>")
vim.keymap.set("n", "<leader><S-CR>", ":lcd %:p:h<CR>")

----- COPY CURRENT RELATIVE PATH
vim.keymap.set("n", "y%", function()
    local path = vim.fn.expand("%:.")
    vim.fn.setreg("+", "@" .. path .. " ")
    vim.notify("Copied relative path: @" .. path)
end, { desc = "Copy relative file path" })

vim.keymap.set("n", "y^", function()
    local path = vim.fn.expand("%:.") .. ":" .. vim.fn.line(".")
    vim.fn.setreg("+", "@" .. path .. " ")
    vim.notify("Copied path with line: @" .. path)
end, { desc = "Copy relative file path with line number" })
