return {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function () 
        require("nvim-treesitter").install({
            "bash", "c", "lua", "vim", "vimdoc", "sql",
            "rust", "python", "javascript", "html",
            "markdown", "markdown_inline",
        })
        vim.api.nvim_create_autocmd("FileType", {
            callback = function()
                pcall(vim.treesitter.start)
            end,
        })
    end,
}
