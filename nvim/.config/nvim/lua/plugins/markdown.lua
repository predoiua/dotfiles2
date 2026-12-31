return {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = "markdown",
    dependencies = { "nvim-treesitter/nvim-treesitter", "echasnovski/mini.icons" },
    opts = {},
    init = function()
        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("markdown-options", { clear = true }),
            pattern = "markdown",
            callback = function(event)
                -- Floating docs (LSP hover) are markdown too: leave those alone
                if vim.bo[event.buf].buftype ~= "" then return end
                vim.opt_local.wrap = true
                vim.opt_local.linebreak = true
                vim.opt_local.spell = true
                vim.keymap.set("n", "<leader>tm", "<cmd>RenderMarkdown toggle<CR>",
                    { buffer = event.buf, desc = "[T]oggle [M]arkdown rendering" })
            end,
        })
    end,
}
