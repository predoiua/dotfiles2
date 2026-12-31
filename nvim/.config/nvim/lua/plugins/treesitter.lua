return {
    {
        "nvim-treesitter/nvim-treesitter",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            require("nvim-treesitter").install({
                "bash", "c", "lua", "vim", "vimdoc", "sql",
                "rust", "python", "javascript", "html",
                "markdown", "markdown_inline",
                "toml", "yaml", "json",
            })
            vim.opt.foldlevelstart = 99 -- files open with every fold open
            vim.api.nvim_create_autocmd("FileType", {
                callback = function()
                    if pcall(vim.treesitter.start) then
                        vim.opt_local.foldmethod = "expr"
                        vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"
                    end
                end,
            })
        end,
    },
    {
        -- Functions, classes and arguments as text objects: daf, cif, via ...
        "nvim-treesitter/nvim-treesitter-textobjects",
        branch = "main",
        lazy = false,
        init = function()
            vim.g.no_python_maps = 1 -- its own ]m also stops at classes
        end,
        config = function()
            require("nvim-treesitter-textobjects").setup({
                select = {
                    lookahead = true,
                    -- Whole lines, so a cut function pastes cleanly somewhere else
                    selection_modes = { ["@function.outer"] = "V", ["@class.outer"] = "V" },
                },
                move = { set_jumps = true },
            })
            local select = require("nvim-treesitter-textobjects.select")
            local move = require("nvim-treesitter-textobjects.move")
            for lhs, query in pairs({
                af = "@function.outer", ["if"] = "@function.inner",
                ac = "@class.outer", ic = "@class.inner",
                aa = "@parameter.outer", ia = "@parameter.inner",
            }) do
                vim.keymap.set({ "x", "o" }, lhs, function()
                    select.select_textobject(query, "textobjects")
                end, { desc = query:sub(2) })
            end
            vim.keymap.set({ "n", "x", "o" }, "]m", function()
                move.goto_next_start("@function.outer", "textobjects")
            end, { desc = "Next function" })
            vim.keymap.set({ "n", "x", "o" }, "[m", function()
                move.goto_previous_start("@function.outer", "textobjects")
            end, { desc = "Previous function" })
        end,
    },
    {
        -- Keeps the enclosing function or class header visible at the top
        "nvim-treesitter/nvim-treesitter-context",
        event = { "BufReadPost", "BufNewFile" },
        opts = { max_lines = 3 },
    },
}
