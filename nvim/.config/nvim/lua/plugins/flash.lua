-- Jump anywhere on screen. Replaces EasyMotion and Sneak.
-- Labels are drawn on top of the text: the buffer is never modified.

-- Label every match of a vim regex, without typing anything
local function labels(pattern, forward)
    return function()
        require("flash").jump({
            search = { mode = "search", max_length = 0, forward = forward, wrap = false, multi_window = false },
            label = { after = { 0, 0 } },
            pattern = type(pattern) == "function" and pattern() or pattern,
        })
    end
end

-- Starts of words on the current line only
local function words_on_line()
    return ([[\%%%dl\<]]):format(vim.fn.line("."))
end

local modes = { "n", "x", "o" }

return {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
        { "s", function() require("flash").jump() end, mode = modes, desc = "Jump: type characters, then the label" },
        { "S", function() require("flash").treesitter() end, mode = { "n", "o" }, desc = "Select a syntax block" },
        { "Z", function() require("flash").treesitter() end, mode = "x", desc = "Select a syntax block" },

        { "<leader>h", labels(words_on_line, false), mode = modes, desc = "Jump to a word: line, backward" },
        { "<leader>l", labels(words_on_line, true), mode = modes, desc = "Jump to a word: line, forward" },
        { "<leader>j", labels("^", true), mode = modes, desc = "Jump to a line below" },
        { "<leader>k", labels("^", false), mode = modes, desc = "Jump to a line above" },
        { "<leader>w", labels([[\<]], true), mode = modes, desc = "Jump to a word ahead" },
    },
}
