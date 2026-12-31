-- :Kata   open the practice project (created on first use)
-- :Kata!  throw your changes away and start again
local target = vim.fn.stdpath("cache") .. "/kata"
local source = vim.fn.stdpath("config") .. "/learn"

local function git(...)
    -- A local identity, so practice commits never use or need yours
    local cmd = { "git", "-c", "user.name=kata", "-c", "user.email=kata@localhost", "-c", "commit.gpgsign=false", ... }
    local out = vim.system(cmd, { cwd = target, text = true }):wait()
    if out.code ~= 0 then error("git failed: " .. (out.stderr or "")) end
end

local function copy(from, to)
    vim.fn.mkdir(to, "p")
    for name, kind in vim.fs.dir(from) do
        if kind == "directory" then
            if name ~= "__pycache__" and name:sub(1, 1) ~= "." then copy(from .. "/" .. name, to .. "/" .. name) end
        else
            assert(vim.uv.fs_copyfile(from .. "/" .. name, to .. "/" .. name))
        end
    end
end

-- Uncommitted edits to practise the git keys on: two good changes and one bug
local edits = {
    { "python/src/orderflow/service.py", "limit: int = 5", "limit: int = 10" },
    { "python/src/orderflow/service.py", "key=lambda item: (-item[1], item[0])", "key=lambda item: (item[1], item[0])" },
    { "notes/glossary.md", "What one row stands for.", "What one row of a table or view stands for." },
}

local function apply_edits()
    for _, edit in ipairs(edits) do
        local path = target .. "/" .. edit[1]
        local text = table.concat(vim.fn.readfile(path), "\n")
        local from, to = text:find(edit[2], 1, true)
        assert(from, "kata: text to change not found in " .. edit[1])
        text = text:sub(1, from - 1) .. edit[3] .. text:sub(to + 1)
        vim.fn.writefile(vim.split(text, "\n"), path)
    end
end

local function create()
    copy(source .. "/files", target)
    assert(vim.uv.fs_copyfile(source .. "/KATA.md", target .. "/KATA.md"))
    git("init", "-q", "-b", "main")
    git("add", ".gitignore", "python")
    git("commit", "-q", "-m", "orderflow: Python application")
    git("add", "plsql", "tsql")
    git("commit", "-q", "-m", "warehouse: PL/SQL and T-SQL code")
    git("add", "-A")
    git("commit", "-q", "-m", "notes: documentation")
    apply_edits()
end

local function open(reset)
    if reset and vim.uv.fs_stat(target) then
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
            if vim.startswith(vim.api.nvim_buf_get_name(buf), target .. "/") then
                vim.api.nvim_buf_delete(buf, { force = true })
            end
        end
        vim.fs.rm(target, { recursive = true })
    end
    if not vim.uv.fs_stat(target) then create() end
    vim.cmd("silent cd " .. vim.fn.fnameescape(target))
    vim.cmd.edit(vim.fn.fnameescape(target .. "/README.md"))
end

vim.api.nvim_create_user_command("Kata", function(args) open(args.bang) end,
    { bang = true, desc = "Open the practice project (! resets it)" })
vim.api.nvim_create_user_command("Tutorial", function() vim.cmd.edit(vim.fn.fnameescape(source .. "/TUTORIAL.md")) end,
    { desc = "Open the nvim tutorial" })
