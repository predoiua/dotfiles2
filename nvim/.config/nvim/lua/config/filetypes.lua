-- Oracle and T-SQL both use .sql, so look at the content to tell them apart.
-- Oracle -> "plsql" (vim's own syntax copes with packages and &1),
-- everything else -> "sql" (treesitter).

-- Stops vim's sql ftplugin from mapping <C-c>... in insert mode, which delays <C-c>.
vim.g.omni_sql_no_default_maps = 1

local oracle_markers = {
    "&&?%d", "varchar2", "create%s+or%s+replace", "^%s*/%s*$", "%f[%w]nvl%s*%(",
    "%f[%w]sysdate%f[%W]", "%f[%w]number%s*%(", "^%s*@@?[%w_/%.]+%.sql", "%f[%w]dbms_",
    "from%s+dual%f[%W]", "^%s*whenever%s+sqlerror",
}
local other_markers = {
    "^%s*go%s*$", "%[[%w_ ]+%]", "nvarchar", "getdate%s*%(", "isnull%s*%(", "%f[%w]dbo%.",
    "create%s+or%s+alter", "declare%s+@", "set%s+nocount", "%$%$", "::%a", "%f[%w]top%s*%(?%d",
}

local function score(lines, markers)
    local n = 0
    for _, line in ipairs(lines) do
        line = line:lower()
        for _, marker in ipairs(markers) do
            if line:find(marker) then n = n + 1 end
        end
    end
    return n
end

local repo_cache = {}
-- For files that do not say: which dialect do most files in this repo use?
local function repo_dialect(path)
    local root = vim.fs.root(path, ".git")
    if not root or vim.fn.executable("rg") == 0 then return "sql" end
    if not repo_cache[root] then
        local function count(pattern)
            local out = vim.system({ "rg", "-il", "-g", "*.sql", pattern, root }, { text = true }):wait(3000)
            return select(2, (out.stdout or ""):gsub("\n", ""))
        end
        local oracle = count([[varchar2|create\s+or\s+replace|_&\d]])
        local other = count([[nvarchar|\[dbo\]|\bdbo\.|^\s*go\s*$|create\s+or\s+alter]])
        repo_cache[root] = oracle > other and "plsql" or "sql"
    end
    return repo_cache[root]
end

local function detect(path, bufnr)
    local lines = {}
    if bufnr and vim.api.nvim_buf_is_valid(bufnr) then
        lines = vim.api.nvim_buf_get_lines(bufnr, 0, 400, false)
    elseif vim.fn.filereadable(path) == 1 then
        lines = vim.fn.readfile(path, "", 400)
    end
    local oracle, other = score(lines, oracle_markers), score(lines, other_markers)
    if oracle ~= other then return oracle > other and "plsql" or "sql" end
    return repo_dialect(path)
end

local extensions = { sql = detect }
for _, ext in ipairs({ "pks", "pkb", "pck", "pls", "plsql", "prc", "fnc", "trg", "tps", "tpb" }) do
    extensions[ext] = "plsql"
end
vim.filetype.add({ extension = extensions })

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("sql-nav", { clear = true }),
    pattern = { "sql", "plsql", "sh", "bash" },
    callback = function(event)
        require("sql_nav").attach(event.buf)
    end,
})
