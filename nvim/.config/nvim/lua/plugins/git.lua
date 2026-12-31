-- Changed lines in the sign column, and actions on them ("hunks").
-- Repo-wide git pickers (commits, status, branches) are in fzflua.lua.
return {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
        on_attach = function(buf)
            local gs = require("gitsigns")
            local function map(mode, lhs, fn, desc, opts)
                vim.keymap.set(mode, lhs, fn, vim.tbl_extend("force", { buffer = buf, desc = desc }, opts or {}))
            end
            -- In a diff window keep vim's own ]c and [c
            map("n", "]c", function()
                if vim.wo.diff then vim.cmd.normal({ "]c", bang = true }) else gs.nav_hunk("next") end
            end, "Next git change")
            map("n", "[c", function()
                if vim.wo.diff then vim.cmd.normal({ "[c", bang = true }) else gs.nav_hunk("prev") end
            end, "Previous git change")
            map("n", "<leader>gp", gs.preview_hunk, "[G]it [P]review change")
            map("n", "<leader>gb", function() gs.blame_line({ full = true }) end, "[G]it [B]lame line")
            map("n", "<leader>gd", gs.diffthis, "[G]it [D]iff this file")
            map("n", "<leader>ga", gs.stage_hunk, "[G]it [A]dd (stage) change, again to undo")
            map("n", "<leader>gr", gs.reset_hunk, "[G]it [R]eset change")
            map("x", "<leader>ga", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "[G]it [A]dd selected lines")
            map("x", "<leader>gr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "[G]it [R]eset selected lines")
            map({ "o", "x" }, "ih", gs.select_hunk, "git change")
        end,
    },
}
