# nvim for reading and changing code

A guide to **this** configuration. `<Space>` is the leader key, `<C-o>` means Ctrl+o,
`<A-q>` means Alt+q. Open this guide with `:Tutorial`, the practice project with `:Kata`.

Forgot a key? Press `<Space>` and wait: a menu shows what can follow. `<Space>fk` searches all keys.

## 1. Three ideas that explain the rest

**Commands are sentences.** Verb + object: `d` (delete) + `af` (a function) = `daf`.
Learn a few verbs and a few objects, and you get every combination.

| Verbs | Objects and motions |
|---|---|
| `d` delete, `c` change, `y` copy, `v` select | `iw` word, `i"` in quotes, `i(` in brackets, `ip` paragraph |
| `>` indent, `=` re-indent, `gc` comment | `af` / `if` function, `ac` / `ic` class, `aa` / `ia` argument |
| `ga` align | `w` `e` `$` `}` `f,` `t)`, and `s` to any place you can see |

`i` means inside, `a` means around (with the brackets, the comma, the `def` line).

**`.` repeats the last change.** Make a change as one unit, then repeat it elsewhere with `.`.

**Every jump can be undone.** `<C-o>` goes back, `<C-i>` goes forward again. So never
be afraid to follow a definition five levels deep. `<C-t>` goes back one *definition* at a time.

## 2. The navigation loop

Find → jump → read → return. Most of your day is this loop.

### Find

| Key | Finds |
|---|---|
| `<Space>ff` | a file by name. Type fragments: `repopy` finds `repository.py` |
| `<Space>fg` | text in the whole repo |
| `<Space>fw` | the word under the cursor in the whole repo |
| `<Space>fs` | a function, class, SQL object, CTE or heading in **this file** |
| `<Space>fS` | the same in the **whole repo** |
| `<Space>fb` / `<Space>fo` | open files / recent files |
| `<Space>/` | text in this file |
| `<Space>fr` | the last search again, as you left it |
| `-` | the folder of this file (Oil). Edit names like text, `:w` applies. `<C-c>` closes |

In any result list: `<Enter>` opens, `<C-v>` opens in a vertical split, `<C-s>` in a
horizontal one, `<A-a>` selects all, `<A-q>` sends the selection to the quickfix list.

### Jump

| Key | Goes to |
|---|---|
| `gd` | the definition |
| `gr` | every usage |
| `gI` | implementations (for example of a `Protocol` method) |
| `<Space>D` | the type of a variable |
| `K` | nothing: shows the documentation here. `K` again enters the window |
| `]m` / `[m` | next / previous function |
| `]d` / `[d` | next / previous problem |
| `<Space><Space>` | the previous file, and back |

### Move on the screen

`s`, one or two characters of the target, then the label that appears. That is all.
It also works after a verb: `ds` + target deletes up to it.

| Key | Labels |
|---|---|
| `<Space>j` / `<Space>k` | lines below / above |
| `<Space>l` / `<Space>h` | words in this line, right / left |
| `<Space>w` | words ahead |
| `S` | syntax blocks around the cursor: pick one to select it |

Rule of thumb: visible → `s`. Same line → `f` or `t`. Not visible → `/` or `<Space>f…`.

## 3. nvim and tmux together

nvim splits and tmux panes act as one grid. `<C-h>` `<C-j>` `<C-k>` `<C-l>` move left,
down, up and right across both; `<C-\>` returns to the previous one. Inside a result
list, `<C-j>` and `<C-k>` move the selection instead.

| Key | Does |
|---|---|
| `<Space>\|` / `<Space>-` | split nvim side by side / stacked |
| `<C-a>\|` / `<C-a>-` | the same for tmux panes, in the current folder |
| `<C-a>z` | zoom a tmux pane, and back |
| `<C-a>[` | scroll and copy in tmux: `v` selects, `y` copies, `q` leaves |

Copied text is shared between nvim, tmux and the system clipboard.

A layout that works: nvim on the left, a shell on the right for tests. `<C-l>`, `<Up>`,
`<Enter>`, `<C-h>`: tests rerun and you are back in the code.

## 4. Python

Two helpers run in the background: basedpyright (navigation, types, rename) and
ruff (style, formatting). They use the project's `.venv` when there is one.

| Key | Does |
|---|---|
| `<Space>cr` | rename everywhere in the project. Then `:wa` saves all changed files |
| `<Space>ca` | offers fixes: add an import, remove an unused one |
| `<Space>cf` | formats the file, or the selection |
| `<Space>fd` | lists the problems in this file |
| `za`, `zM`, `zR` | fold here, fold all, open all |

How to read an unknown Python project:

1. `<Space>ff` → `pyproject.toml`: entry points and dependencies.
2. `gd` from the entry point down, until you reach the work being done.
3. `<C-o>` back up. `gr` on anything that looks central.
4. `<Space>ff` → the test of that file. Tests show how it is meant to be used.

### Learn Python by reading `orderflow`

`:Kata`, then `python/README.md` gives the order. For each file: read it, find the
construct in your own code with `<Space>fg`, then do the matching exercise.

| Topic | Read | Exercise |
|---|---|---|
| Comprehensions, sorting, grouping | `service.py` | ex01, ex02, ex03 |
| Dataclasses, enums, properties | `models.py` | ex04 |
| Generators | `readers.py` | ex05 |
| Exceptions | `errors.py`, `models.py` | ex06 |
| Context managers, Protocol | `repository.py` | ex07 |
| Decorators | `decorators.py` | ex08 |
| `match` | `readers.py`, `cli.py` | ex09 |
| Threads and asyncio | `concurrency.py` | ex10 |
| Testing | `tests/` | write one more test for `service.py` |

## 5. SQL and PL/SQL

The same keys, powered by text search: no database, and nothing to install or index.
Oracle or SQL Server is recognised from the content of the file.

| Key | Does |
|---|---|
| `gd` | on `pkg_order_&1..get_order`: the code in the package body |
| `gd` | on a table, view, type, CTE, alias, `@variable` or parameter: where it is defined |
| `gd` | on something the repo does not define: lists its usages |
| `gr` | usages in all files, scripts included |
| `<Space>fs` | outline: objects, package members, CTEs |
| `<Space>cs` | switches between declaration and body |
| `gf` | on `@dwh/order/w.sql` in a script: opens that file |
| `<Space>cl` | checks the file with sqlfluff |

Good to know:

- `&1` counts as part of the name: `w_order_&1` is one object.
- If a patch redefines an object, `gd` lists the main definition first and the patches below.
- It matches text, not meaning. Two objects with one name are both listed; a column has no
  definition of its own, so use `gr` on it.
- `<Space>cl` cannot read some object types and packages. In a trial on 366 real Oracle files
  it understood 334. A "cannot parse" message is often valid code. Add a `.sqlfluff` file to a
  repo to choose your own rules; without one, layout and upper/lower case are not checked.

**Tracing a column** from a report to its source:

1. In the `wv_…` view: `gd` on the alias, then on the table → the warehouse table.
2. `gr` on the column → the package that fills it.
3. In the package: `gd` on the view it selects from.
4. In that view: the expression, and `gd` on any function in it.
5. `<C-o>` as often as needed to come back.

**Editing column lists:**

- The same edit on many lines: `<C-v>`, move down, then `I` (insert) or `c` (change), `<Esc>`.
- A different text on each line: record a macro. `qa`, edit one line, end with `j`, `q`, then `9@a`.
- Align the types in a column list: select the lines that start with a comma, `ga`, then `2` and `<Space>`.

## 6. Markdown

| Key | Does |
|---|---|
| `gd` | follows a link, also to a heading in another file |
| `gr` on a heading | who links here |
| `<Space>fs` | headings of this file |
| `<Space>tm` | switches the rendered look on or off |
| `gx` | opens a web link in the browser |
| `z=` on a marked word | spelling suggestions; `zg` accepts the word |

## 7. Git

| Key | Does |
|---|---|
| `]c` / `[c` | next / previous change |
| `<Space>gp` | shows what the change was |
| `<Space>gr` | undoes the change |
| `<Space>ga` | stages the change, or the selected lines |
| `<Space>gb` | who changed this line, when, and why |
| `<Space>gd` | this file next to its last version. `:q` in the old one closes it |
| `<Space>gf` | history of this file |
| `<Space>gs` / `<Space>gc` / `<Space>gB` | changed files / commits / branches |

To compare any two files: open one, then `:vert diffsplit other_file`. `]c` moves
between differences, `:diffoff!` ends it.

## 8. Changing many places

| Situation | Use |
|---|---|
| A Python name | `<Space>cr` |
| The same word in one file, some of them | `*`, `` ` ` `` twice, `cgn`, new text, `<Esc>`, then `.` to change or `n` to skip |
| Text across files | `<Space>fg`, `<A-a>`, `<Enter>`, then `:cdo s/old/new/g \| update` |

## 9. Four weeks, ten minutes a day

Each day: three kata you know, one that is new. Speed comes by itself; aim for no wasted keys.

| Week | Focus | Kata |
|---|---|---|
| 1 | Moving and text objects. No arrow keys, no mouse | 1–9 |
| 2 | The navigation loop, in the practice project and one work repo | 10–16 |
| 3 | SQL and Markdown | 17–23 |
| 4 | Git and larger changes; repeat your slowest five | 24–30 |

When something feels slow, stop and look for the better way: `<Space>fk`, or `:help`.
One new habit at a time works better than ten.

## Cheat sheet

```text
FIND     Space ff file   fg text   fw word   fs symbol here   fS symbol in repo   fr again
JUMP     gd definition   gr usages   gI implementation   K docs   C-o back   C-i forward
SCREEN   s + characters + label    Space j/k lines    Space h/l words    S block
FILES    -  folder    Space Space  previous file    Space fb  open files
TMUX     C-h C-j C-k C-l  move between splits and panes      C-\  previous
TEXT     daf function   cia argument   ci" quotes   cip paragraph   .  repeat
CODE     Space cr rename   ca fix   cf format   ]d next problem   fd all problems
SQL      Space cs spec/body   cl lint   gf open @script
GIT      ]c next change   Space gp preview   ga stage   gr undo   gb blame   gd diff
MARKDOWN gd follow link   Space tm rendered on/off
```
