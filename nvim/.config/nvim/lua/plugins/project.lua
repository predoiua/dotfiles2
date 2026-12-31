return {
    "ahmedkhalf/project.nvim",
    init = function()
        require("project_nvim").setup {
            -- Always work from the git root, so file and text searches cover the
            -- whole repo. The "lsp" method is left out: it uses a removed API.
            detection_methods = { "pattern" },
            patterns = { ".git" },
        }
    end
}
