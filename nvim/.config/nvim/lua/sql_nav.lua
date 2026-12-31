-- SQL navigation built on ripgrep: no index, no database, no language server.
-- Understands SQL*Plus names (pkg_exp_&1, pkg_exp_&1..get_exp, &2..some_table)
-- and T-SQL names ([dbo].[proc], @variables).
local M = {}

local GLOB = "*.{sql,pks,pkb,pck,pls,plsql,prc,fnc,trg,tps,tpb}"

-- Ripgrep (Rust) regexes -----------------------------------------------------
local QUALIFIER = [[(?:[\["]?[\w$#&]+[\]"]?\.{1,2})*]]
local CREATE = [[^\s*(?:create\s+(?:or\s+(?:replace|alter)\s+)?]]
    .. [[(?:(?:no)?force\s+|(?:non)?editionable\s+|(?:global|private)\s+temporary\s+|materialized\s+|public\s+)*]]
    .. [[(?:procedure|proc|function|view|table|trigger|package\s+body|package|type\s+body|type|sequence|synonym)]]
    .. [[|alter\s+(?:procedure|proc|function|view|trigger))\s+(?:if\s+not\s+exists\s+)?]]
local MEMBER = [[^\s*(?:(?:overriding|final|static|member|constructor|map|order)\s+)*(?:procedure|function)\s+]]
local NAME_END = [[(?:[^\w$#&.\]"]|\.\s|$)]]

-- "pkg_exp_&1" -> regex that accepts any substitution variable in that place
local function name_regex(name)
    local out = name:gsub("[%.%$%^%(%)%[%]%*%+%?%{%}|\\]", "\\%0")
    return (out:gsub("&+[%w_]+", "&&?\\w+\\.?"))
end

-- Identifier under the cursor -----------------------------------------------
-- Reads one dotted name starting at `i`. Returns its parts and the end column.
local function read_chain(line, i)
    local parts = {}
    while true do
        local start, text = i, ""
        local quoted = line:match("^%[([^%]]+)%]", i) or line:match('^"([^"]+)"', i)
        if quoted then
            text, i = quoted, i + #quoted + 2
        else
            while true do
                local var = line:match("^&&?[%w_]+", i)
                local word = var or line:match("^[%w_$#@]+", i)
                if not word then break end
                text, i = text .. word, i + #word
                -- In SQL*Plus the first dot after a variable only ends its name
                if var and line:sub(i, i) == "." then i = i + 1 end
            end
        end
        if text == "" then break end
        table.insert(parts, { text = text, first = start, last = i - 1 })
        if line:sub(i, i) == "." and line:match('^[%w_$#@&%["]', i + 1) then
            i = i + 1
        else
            break
        end
    end
    return parts, i
end

-- Returns the name under the cursor and what stands before its dot, if anything.
local function under_cursor()
    local line, col = vim.api.nvim_get_current_line(), vim.api.nvim_win_get_cursor(0)[2] + 1
    local i = 1
    while i <= #line do
        if line:match('^[%w_$#@&%["]', i) then
            local parts, stop = read_chain(line, i)
            if #parts > 0 then
                for n, part in ipairs(parts) do
                    if col >= part.first and col <= part.last then
                        return part.text, parts[n - 1] and parts[n - 1].text, parts[n + 1] and parts[n + 1].text
                    end
                end
                i = math.max(stop, i + 1)
            else
                i = i + 1
            end
        else
            i = i + 1
        end
    end
end

-- Same name, ignoring case and which variable is used (&1 or &sch)
local function same(a, b)
    local function norm(s) return (s:lower():gsub("&+[%w_]+%.?", "&")) end
    return a ~= nil and b ~= nil and norm(a) == norm(b)
end

-- Files ----------------------------------------------------------------------
local function buf_path() return vim.fs.normalize(vim.api.nvim_buf_get_name(0)) end

local function repo_root()
    return vim.fs.root(0, ".git") or vim.fs.dirname(buf_path())
end

local function rg(pattern)
    local root = repo_root()
    local cmd = { "rg", "--vimgrep", "-i", "--no-messages", "--hidden", "-g", GLOB, "-g", "!.git", "-e", pattern, "." }
    local out = vim.system(cmd, { cwd = root, text = true }):wait()
    local hits = {}
    for row in vim.gsplit(out.stdout or "", "\n", { trimempty = true }) do
        local file, lnum, col, text = row:match("^(.-):(%d+):(%d+):(.*)$")
        if file then
            file = file:gsub("^%./", "")
            table.insert(hits, {
                file = file, path = vim.fs.normalize(root .. "/" .. file),
                lnum = tonumber(lnum), col = tonumber(col), text = vim.trim(text),
                patch = ("/" .. file:lower()):find("/patch") ~= nil,
            })
        end
    end
    return hits
end

-- Lines of a file, from its buffer when loaded (so unsaved edits count)
local function lines_of(path)
    local buf = vim.fn.bufnr("^" .. vim.fn.escape(path, "[]*?{}\\^$") .. "$")
    if buf > 0 and vim.api.nvim_buf_is_loaded(buf) then
        return vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    end
    return vim.fn.filereadable(path) == 1 and vim.fn.readfile(path) or {}
end

-- Structure of a file --------------------------------------------------------
-- "create or replace package body x_&1 is" -> "package body", "x_&1", "dbo"
local function parse_create(line)
    local l = line:lower():gsub("%-%-.*$", "")
    local first = l:match("^%s*(%a+)%s")
    if first ~= "create" and first ~= "alter" then return end
    for _, kind in ipairs({
        "package%s+body", "type%s+body", "package", "type", "procedure", "proc", "function",
        "view", "table", "trigger", "sequence", "synonym",
    }) do
        local _, stop = l:find("%f[%w]" .. kind .. "%s+")
        if stop then
            if first == "alter" and (kind == "table" or kind == "type" or kind == "package") then return end
            local at = stop + 1
            local _, skip = l:find("^if%s+not%s+exists%s+", at)
            local parts = read_chain(line, skip and skip + 1 or at)
            if #parts == 0 then return end
            local name = parts[#parts].text
            return (kind:gsub("%%s%+", " ")), name, parts[#parts - 1] and parts[#parts - 1].text
        end
    end
end

local function parse_member(line)
    local rest = line:lower():gsub("^%s+", "")
    while true do
        local word, tail = rest:match("^(%a+)%s+(.*)$")
        if not word then return end
        if word == "procedure" or word == "function" then
            local name = line:sub(#line - #tail + 1):match("^[%w_$#&]+")
            return name
        elseif not vim.list_contains({ "overriding", "final", "static", "member", "constructor", "map", "order" }, word) then
            return
        end
        rest = tail
    end
end

-- Does the procedure/function starting here have a body, or only a declaration?
local function has_body(lines, lnum)
    local depth = 0
    for n = lnum, math.min(#lines, lnum + 300) do
        local l = lines[n]:lower():gsub("%-%-.*$", "")
        local i = 1
        while i <= #l do
            local word = l:match("^[%w_$#&]+", i)
            if word then
                if depth == 0 and (word == "is" or word == "as") then return true end
                i = i + #word
            else
                local char = l:sub(i, i)
                if char == "(" then depth = depth + 1
                elseif char == ")" then depth = depth - 1
                elseif char == ";" and depth == 0 then return false end
                i = i + 1
            end
        end
    end
    return false
end

-- Package or type that contains the line: name, is_body, line number
local function container_of(lines, lnum)
    for n = math.min(lnum, #lines), 1, -1 do
        local kind, name = parse_create(lines[n])
        if kind then
            if kind:find("^package") or kind:find("^type") then
                return name, kind:find("body") ~= nil, n
            end
            return
        end
    end
end

-- Jumping --------------------------------------------------------------------
local function push_tag(from, name)
    vim.fn.settagstack(from.win, { items = { { bufnr = from.buf, from = from.pos, tagname = name } } }, "t")
end

local function here()
    local pos = vim.fn.getpos(".")
    pos[1] = vim.api.nvim_get_current_buf()
    return { win = vim.api.nvim_get_current_win(), buf = pos[1], pos = pos }
end

local function jump(hit, name)
    push_tag(here(), name)
    vim.cmd("normal! m'")
    if hit.path ~= buf_path() then vim.cmd.edit(vim.fn.fnameescape(hit.path)) end
    vim.api.nvim_win_set_cursor(0, { hit.lnum, 0 })
    -- Put the cursor on the name itself
    local line = vim.api.nvim_get_current_line()
    local at = line:lower():find(name:lower(), 1, true)
    if at then vim.api.nvim_win_set_cursor(0, { hit.lnum, at - 1 }) end
    vim.cmd("normal! zvzz")
end

local function pick(hits, title, name, with_nth)
    local actions, from = require("fzf-lua.actions"), here()
    local entries = vim.tbl_map(function(h)
        return ("%s:%d:%d:%s"):format(h.file, h.lnum, h.col or 1, h.text)
    end, hits)
    require("fzf-lua").fzf_exec(entries, {
        cwd = repo_root(),
        previewer = "builtin",
        winopts = { title = " " .. title .. " " },
        fzf_opts = { ["--delimiter"] = ":", ["--with-nth"] = with_nth, ["--no-sort"] = true },
        actions = {
            ["enter"] = function(selected, opts)
                push_tag(from, name)
                actions.file_edit_or_qf(selected, opts)
            end,
            ["ctrl-s"] = actions.file_split,
            ["ctrl-v"] = actions.file_vsplit,
            ["ctrl-t"] = actions.file_tabedit,
            ["alt-q"] = actions.file_sel_to_qf,
        },
    })
end

local function is_here(hit)
    return hit.path == buf_path() and hit.lnum == vim.api.nvim_win_get_cursor(0)[1]
end

-- Jump if there is one hit, choose if there are more. False when there is none.
local function go(hits, name)
    hits = vim.tbl_filter(function(h) return not is_here(h) end, hits)
    if #hits == 0 then return false end
    -- Main definitions first, patches after
    local main, patch = {}, {}
    for _, h in ipairs(hits) do table.insert(h.patch and patch or main, h) end
    vim.list_extend(main, patch)
    if #main == 1 then jump(main[1], name) else pick(main, "Definitions of " .. name, name) end
    return true
end

-- Lookups --------------------------------------------------------------------
local function local_hit(lnum, col)
    return { path = buf_path(), file = vim.fn.expand("%:t"), lnum = lnum, col = col or 1, text = "" }
end

-- Matches "name as (" and "name (a, b) as (", also when "(" is on the next line
local function cte_name(lines, n)
    local text = lines[n]:gsub("%-%-.*$", "")
    local name, rest = text:match("^%s*[wW][iI][tT][hH]%s+([%w_$#&%[%]\"]+)%s*(.*)$")
    if not name then name, rest = text:match("^[%s,)]*([%w_$#&%[%]\"]+)%s*(.*)$") end
    if not name or name:match("^%d") then return end
    rest = rest:lower():gsub("^%b()%s*", "")
    local tail = rest:match("^as%s*(.*)$")
    if not tail then return end
    if tail == "" then tail = vim.trim(lines[n + 1] or "") end
    tail = tail:gsub("^not%s+", ""):gsub("^materialized%s*", "")
    if tail:sub(1, 1) == "(" then return (name:gsub('[%[%]"]', "")) end
end

local function find_cte(name)
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    local cur = vim.api.nvim_win_get_cursor(0)[1]
    -- Closest one above the cursor: a file may hold several views with equal CTE names
    for n = cur, 1, -1 do
        if same(cte_name(lines, n), name) then return local_hit(n) end
        if n < cur and parse_create(lines[n]) then return end
    end
end

-- "@total" or a PL/SQL parameter/variable: first mention in the enclosing routine
local function find_variable(name)
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    local cur, first = vim.api.nvim_win_get_cursor(0)[1], 1
    for n = cur, 1, -1 do
        if parse_create(lines[n]) or parse_member(lines[n]) or lines[n]:lower():match("^%s*go%s*$") then
            first = n
            break
        end
    end
    for n = first, cur do
        local l = " " .. lines[n]:lower():gsub("%-%-.*$", "") .. " "
        local at = l:find("[^%w_$#@.]" .. vim.pesc(name:lower()) .. "[^%w_$#]")
        if at then return local_hit(n) end
    end
end

-- "srv" in srv.trip_code: the table or CTE it stands for, in this statement
local function find_alias(name)
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    local cur, best = vim.api.nvim_win_get_cursor(0)[1], nil
    local pattern = "%f[%w]" .. vim.pesc(name:lower()) .. "%f[^%w_]"
    local keywords = { "select", "where", "on", "and", "or", "set", "when", "then", "else", "by",
        "from", "join", "into", "update", "table", "as", "exec", "execute", "apply", "return" }
    local function check(n)
        local l = lines[n]:lower():gsub("%-%-.*$", "") .. " "
        local before = l:match("^(.-)%s" .. pattern)
        if before then
            before = before:gsub("%s+as$", "")
            local ref = before:match("([%w_$#&%.%[%]\")]+)$")
            local lead = before:match("^%s*(.-)%s*[%w_$#&%.%[%]\")]+$") or ""
            local after_from = lead == "" or lead:match("from$") or lead:match("join$") or lead:match(",$") or lead:match("^,?$")
            if ref and after_from and not vim.list_contains(keywords, ref) then return true end
        end
    end
    for distance = 0, #lines do
        for _, n in ipairs({ cur + distance, cur - distance }) do
            if not best and lines[n] and check(n) then best = n end
        end
        if best then return local_hit(best) end
    end
end

local function find_objects(name, schema)
    local hits = rg(CREATE .. QUALIFIER .. [[[\["]?]] .. name_regex(name) .. [[[\]"]?]] .. NAME_END)
    local specs, bodies, in_schema = {}, {}, {}
    for _, h in ipairs(hits) do
        local kind, _, hit_schema = parse_create(h.text)
        table.insert((kind or ""):find("body") and bodies or specs, h)
        if schema and same(hit_schema, schema) then table.insert(in_schema, h) end
    end
    if #in_schema > 0 then return in_schema end
    return #specs > 0 and specs or bodies
end

-- Procedures/functions inside packages and types. `owner` limits it to one package.
local function find_members(name, owner)
    local impl, decl = {}, {}
    local cache = {}
    for _, h in ipairs(rg(MEMBER .. name_regex(name) .. NAME_END)) do
        cache[h.path] = cache[h.path] or lines_of(h.path)
        local lines = cache[h.path]
        local container, in_body = container_of(lines, h.lnum)
        if container and (not owner or same(container, owner)) then
            h.container = container
            table.insert(in_body and has_body(lines, h.lnum) and impl or decl, h)
        end
    end
    return impl, decl
end

-- Public actions -------------------------------------------------------------
function M.usages(name)
    name = name or under_cursor()
    if not name then return vim.notify("No name under the cursor") end
    local before = name:sub(1, 1) == "@" and "" or [[(?:^|[^\w$#&@])]]
    push_tag(here(), name)
    require("fzf-lua").grep({
        cwd = repo_root(),
        search = before .. name_regex(name) .. [[(?:[^\w$#&]|$)]],
        no_esc = true,
        rg_opts = "--column --line-number --no-heading --color=always --smart-case -i --hidden -g '!.git' --max-columns=4096 -e",
        winopts = { title = " Usages of " .. name .. " " },
    })
end

function M.definition()
    local name, owner, member = under_cursor()
    -- On the schema of [dbo].[x] or &2..x: go to x itself
    if name and member and (name:match("^&+[%w_]+$") or same(name, "dbo")) then
        name, owner, member = member, name, nil
    end
    if not name then return vim.notify("No name under the cursor") end

    if name:sub(1, 1) == "@" then
        local hit = find_variable(name)
        if hit and go({ hit }, name) then return end
        return vim.notify(name .. ": already at its first mention")
    end

    if owner then
        local impl, decl = find_members(name, owner)
        if go(#impl > 0 and impl or decl, name) then return end
    else
        local cte = find_cte(name)
        if cte and go({ cte }, name) then return end
        -- A call inside the same package
        local container = container_of(vim.api.nvim_buf_get_lines(0, 0, -1, false), vim.api.nvim_win_get_cursor(0)[1])
        if container and not member then
            local impl, decl = find_members(name, container)
            if go(#impl > 0 and impl or decl, name) then return end
        end
    end

    if go(find_objects(name, owner), name) then return end
    if owner == nil then
        local hit = member and find_alias(name) or find_variable(name)
        if hit and go({ hit }, name) then return end
    end
    -- Any other schema name: [star].[x]
    if member and go(find_objects(member, name), member) then return end

    vim.notify(name .. " is not defined elsewhere in this repo; showing usages")
    M.usages(name)
end

-- Switch between declaration (spec) and implementation (body)
function M.toggle_body()
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    local cur = vim.api.nvim_win_get_cursor(0)[1]
    local owner, in_body, owner_line = container_of(lines, cur)
    if not owner then return vim.notify("Not inside a package or type") end

    -- The routine the cursor is on (spec) or inside of (body)
    local member
    for n = cur, owner_line + 1, -1 do
        member = parse_member(lines[n])
        if member or not in_body then break end
    end
    if member then
        local impl, decl = find_members(member, owner)
        -- Leave out forward declarations inside the body
        decl = vim.tbl_filter(function(h)
            local _, body = container_of(lines_of(h.path), h.lnum)
            return not body
        end, decl)
        if go(in_body and decl or impl, member) then return end
    end
    local hits = vim.tbl_filter(function(h)
        local kind = parse_create(h.text) or ""
        return (kind:find("package") or kind:find("type")) and (kind:find("body") ~= nil) ~= in_body
    end, rg(CREATE .. QUALIFIER .. [[[\["]?]] .. name_regex(owner) .. [[[\]"]?]] .. NAME_END))
    if not go(hits, owner) then vim.notify("No matching " .. (in_body and "spec" or "body") .. " for " .. owner) end
end

-- Objects, package members and CTEs of the current file
function M.outline_items()
    local lines, items = vim.api.nvim_buf_get_lines(0, 0, -1, false), {}
    local file = vim.fs.relpath(repo_root(), buf_path()) or buf_path()
    for n, line in ipairs(lines) do
        local kind, name = parse_create(line)
        local text
        if kind then
            text = kind .. " " .. name
        elseif parse_member(line) then
            text = "    " .. vim.trim(line)
        else
            local cte = cte_name(lines, n)
            text = cte and "  cte " .. cte
        end
        if text then table.insert(items, { file = file, lnum = n, text = text }) end
    end
    return items
end

function M.outline()
    pick(M.outline_items(), "Outline", vim.fn.expand("%:t"), "2,4..")
end

function M.workspace_symbols()
    pick(rg("(?:" .. CREATE .. "|" .. MEMBER .. [[)\S+]]), "SQL objects in the repo", "symbols")
end

-- "@dwh/cf/bir_cf.sql $code" -> the script, looked up from this folder upwards
function M.script_path(line)
    local target = line:match("^%s*@@?%s*([%w_/%.%-]+)") or line:match("%s@@?([%w_/%.%-]+%.sql)")
    if not target then return end
    if not target:match("%.%w+$") then target = target .. ".sql" end
    local root = repo_root()
    local dir = vim.fs.dirname(buf_path())
    while dir and #dir >= #root do
        local path = dir .. "/" .. target
        if vim.fn.filereadable(path) == 1 then return path end
        dir = vim.fs.dirname(dir)
    end
    -- e.g. scripts started from a sibling folder
    local found = vim.fs.find(function(name, path)
        return vim.endswith(path .. "/" .. name, "/" .. target)
    end, { path = root, type = "file", limit = 1 })
    return found[1]
end

function M.goto_script()
    local path = M.script_path(vim.api.nvim_get_current_line())
    if path then
        push_tag(here(), vim.fs.basename(path))
        vim.cmd("normal! m'")
        vim.cmd.edit(vim.fn.fnameescape(path))
    else
        local ok, err = pcall(vim.cmd, "normal! gf")
        if not ok then vim.notify(tostring(err):gsub("^.-(E%d+)", "%1"), vim.log.levels.WARN) end
    end
end

-- Lint with sqlfluff, on demand only: old code would drown in warnings.
local namespace = vim.api.nvim_create_namespace("sqlfluff")
function M.lint()
    if vim.fn.executable("sqlfluff") == 0 then
        return vim.notify("sqlfluff is missing: uv tool install sqlfluff", vim.log.levels.WARN)
    end
    local buf = vim.api.nvim_get_current_buf()
    local oracle = vim.bo[buf].filetype == "plsql"
    local text = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n") .. "\n"
    if oracle then
        -- sqlfluff cannot read &1. Same-length stand-ins keep the columns right.
        text = text:gsub("&(%w)%.%.", "x%1_."):gsub("&(%w)", "x%1")
    end
    local cmd = { "sqlfluff", "lint", "-", "--format", "json", "--stdin-filename", buf_path() }
    if not vim.fs.root(buf, ".sqlfluff") then
        -- Without project rules, report problems and not layout or keyword case
        vim.list_extend(cmd, { "--dialect", oracle and "oracle" or "tsql", "--exclude-rules", "layout,capitalisation" })
    end
    vim.notify("sqlfluff is running...")
    vim.system(cmd, { stdin = text, text = true, cwd = vim.fs.dirname(buf_path()) }, vim.schedule_wrap(function(out)
        if not vim.api.nvim_buf_is_valid(buf) then return end
        local ok, result = pcall(vim.json.decode, out.stdout or "")
        if not ok then
            return vim.notify("sqlfluff failed: " .. (out.stderr or ""):sub(1, 300), vim.log.levels.ERROR)
        end
        local items, unparsed = {}, 0
        for _, violation in ipairs((result[1] or {}).violations or {}) do
            if violation.code == "PRS" then unparsed = unparsed + 1 end
            table.insert(items, {
                lnum = violation.start_line_no - 1, col = math.max(violation.start_line_pos - 1, 0),
                message = violation.code .. ": " .. violation.description:gsub("\n.*", ""),
                severity = vim.diagnostic.severity.WARN, source = "sqlfluff",
            })
        end
        vim.diagnostic.set(namespace, buf, items)
        local note = unparsed > 0 and (" (%d part(s) sqlfluff cannot parse; often valid Oracle code)"):format(unparsed) or ""
        vim.notify(("sqlfluff: %d finding(s)%s"):format(#items, note))
    end))
end

M._under_cursor = under_cursor -- for tests

function M.attach(buf)
    local function map(lhs, fn, desc)
        vim.keymap.set("n", lhs, function() fn() end, { buffer = buf, desc = "SQL: " .. desc })
    end
    map("gf", M.goto_script, "open @script under cursor")
    local ft = vim.bo[buf].filetype
    if ft ~= "sql" and ft ~= "plsql" then return end
    vim.bo[buf].commentstring = "-- %s"
    map("gd", M.definition, "go to definition")
    map("gr", M.usages, "usages in the repo")
    map("<leader>fs", M.outline, "outline of this file")
    map("<leader>fS", M.workspace_symbols, "all SQL objects in the repo")
    map("<leader>cs", M.toggle_body, "switch spec / body")
    map("<leader>cl", M.lint, "lint with sqlfluff")
end

return M
