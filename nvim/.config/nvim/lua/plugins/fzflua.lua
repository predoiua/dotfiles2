return {
    "ibhagwan/fzf-lua",
    -- optional for icon support
    dependencies = { "nvim-tree/nvim-web-devicons" },
    -- or if using mini.icons/mini.nvim
    -- dependencies = { "echasnovski/mini.icons" },
    opts = {
        files = {
                -- rg command used for finding files
                cmd = "rg --files --hidden --follow --glob '!.git/*'",
                --default
                --cmd = "rg --files --color never -g '!.git'",
        },
        winopts = {
                width = 0.98,
                height = 0.85,
                row = 0.5,
                col = 0.5,
                preview = {
                        layout = "flex", -- or "horizontal" / "vertical" / "flex"
                        wrap = "wrap"
                },
        },
    },
    keys={
        { "<leader>ff", function() require('fzf-lua').files() end, desc="Find Files in project directory" },
        { "<leader>fg", function() require('fzf-lua').live_grep() end, desc="Find by grepping in project directory" },
        { "<leader>fb", function() require("fzf-lua").buffers() end, desc = "[,] Find buffers", },
--        { "<leader>;", function() require("fzf-lua").buffers() end, desc = "[,] Find buffers", },
        { "<leader>fo", function() require("fzf-lua").oldfiles() end, desc = "[F]ind [O]ld Files", },
        { "<leader>/", function() require("fzf-lua").lgrep_curbuf() end, desc = "[/] Live grep the current buffer", },
-- code navigation
        { "<leader>fs", function() require("fzf-lua").lsp_document_symbols() end, desc = "", },
        { "<leader>fd", function() require("fzf-lua").diagnostics_document() end, desc = "[F]ind [D]iagnostics", },
-- git
        { "<leader>gc", function() require("fzf-lua").git_commits() end, desc = "", },
        { "<leader>gs", function() require("fzf-lua").git_status() end, desc = "", },
-- other
        { "<leader>fh", function() require("fzf-lua").helptags() end, desc = "[F]ind [H]elp", },
        { "<leader>fk", function() require("fzf-lua").keymaps() end, desc = "[F]ind [K]eymaps", },
        { "<leader>fbi", function() require("fzf-lua").builtin() end, desc = "[F]ind [B]uiltin FZF", },
        { "<leader>fw", function() require("fzf-lua").grep_cword() end, desc = "[F]ind current [W]ord", },
        { "<leader>fW", function() require("fzf-lua").grep_cWORD() end, desc = "[F]ind current [W]ORD", },
        { "<leader>fr", function() require("fzf-lua").resume() end, desc = "[F]ind [R]esume", },
        { "<leader>fc", function() require('fzf-lua').files({cwd=vim.fn.stdpath("config")}) end, desc="Find in neovim configuration" },
    }
}
