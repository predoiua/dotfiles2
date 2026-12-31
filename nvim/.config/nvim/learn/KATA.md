# Kata

Short exercises to repeat until your fingers know them. Start with `:Kata`; `:Kata!`
resets the project. Solutions are at the bottom: try first, then `/^### 7` to see number 7.

How to practise: do it once slowly, look at the solution, press `u` until the file is
clean, then do it three times in a row. Move on when you no longer think about the keys.

## Level 1: move

Open `python/src/orderflow/service.py` with `<Space>ff`.

1. From the top of the file, reach the word `ranked` in `top_customers` without scrolling key by key.
2. On the line `ranked = sorted(...)`, reach `item` near the end in at most three keys. Come back.
3. Jump from the name `TRANSITIONS` to where it is used, then return to exactly where you were.
4. Walk through the file function by function, down and up.

## Level 2: edit with objects

5. `cli.py`: change the help text `show the best customers` to `rank customers`. Target: 5 keys plus the text.
6. `decorators.py`: remove the argument `attempts: int = 3` from `retry`, comma and all. Undo.
7. `service.py`: move the whole method `units_by_sku` above the first method of the file. Undo.
8. `plsql/dwh/order/w.sql`: rename the CTE `ranked` to `newest` in all three places. Type the new name once.
9. `plsql/ods/proc/pkg_order.sql`: comment out the `set status` line, then restore it.

## Level 3: find your way in a repo

10. Open `repository.py` by typing at most seven characters after `<Space>ff`.
11. From `service.import_orders(...)` in `cli.py`, reach the SQL that inserts an order line, using only
    jumps. On the way, say why `OrderRepository` exists. Then return to `cli.py`.
12. Who uses `Order.total`? Answer without a text search. Why is a text search worse here?
13. Open the class `SqliteOrderRepository` without knowing its file.
14. In `repository.py`, go to `_to_order` using the outline, and show the documentation of a name you do not know.
15. In `models.py`, add the line `foo = undefined_name` to a method. Jump to the problem, list all problems, undo.
16. Put nvim and a tmux shell side by side. Run the tests, return to the code, and split nvim to see
    `service.py` and its test together. Move through all three with four keys.

## Level 4: SQL and Markdown

17. `plsql/install.sh`: open the script that creates the warehouse view, straight from its line.
18. `plsql/ods/view/order.sql`: how is `amount_ref` calculated? Follow it down to the table with the rates, then come back.
19. `w.sql`: what is `ct` in `ct.TOTAL_AMOUNT_REF`? Reach the CTE behind it.
20. `pkg_order.sql`: from the declaration of `insert_order`, go to its code and back.
21. Trace `AMOUNT_REF` from `w.sql` back to the source tables. Name every object on the way.
22. In `w.sql`, put double quotes around the four column names from `CUSTOMER_NAME` to `ORDER_STATUS`
    (`c."CUSTOMER_NAME"`), editing only one line by hand. In `pkg_order.sql`, change `p_order.` to `p_row.`
    in the nine lines of the `values` list in one go.
23. `notes/index.md`: follow the link to *Reference currency*, find out which notes link there, and return.

## Level 5: git and real changes

24. `service.py` has two uncommitted changes. One is a bug. Find them, undo the bug, stage the other.
25. `plsql/patch/ods/order_view.sql` replaces a view. Compare it with the original: what was added, what was lost?
26. Rename `Order.total` to `grand_total` in the whole project, save everything and run the tests.
27. Rename the variable `logger` to `log` in the line that creates it, in all three files, with one command.
    Then `:Kata!`, as this breaks the code.
28. Add a column `channel_code` everywhere it is needed: the type, `get_order`, `insert_order`, the
    warehouse table and `w.sql`. Use the outline, `gr` and `.`; do not scroll to search.
29. Solve `python/exercises/ex01_comprehensions.py` with the tests running in a tmux pane. One exercise a day.
30. Do kata 11, 18 or 21 in a repo from work, on code you have never read.

# Solutions

### 1
`sranked`, then the label. Usually two or three letters are enough.

### 2
`<Space>l` and the label, or `fi` then `;` to repeat. Back: `<C-o>` or `0`.

### 3
`*` jumps to the next use. `''` returns to the line, or `<C-o>`.

### 4
`]m` and `[m`. For blocks between empty lines: `}` and `{`.

### 5
`ci"` works from anywhere on the line before or inside the quotes; with several strings
on the line, first put the cursor inside: `/show<Enter>` then `ci"rank customers<Esc>`.

### 6
Cursor on `attempts`, then `daa`. `u` undoes.

### 7
Cursor in the method: `daf`, then `gg`, `]m`, `P`. `u` undoes.

### 8
Cursor on `ranked`: `*`, then ` `` ` (two backticks) to come back, `cgn`, `newest`, `<Esc>`, and `.` twice.

### 9
`gcc`, twice.

### 10
`<Space>ff`, `repopy`, `<Enter>`.

### 11
`gd` on `import_orders`, `gd` on `save_all`: this is the `Protocol`, only a description.
`gI` lists the implementations; pick `SqliteOrderRepository`. Then `gd` on `_save`.
`<C-o>` several times returns. The Protocol lets the service work with SQLite or with the
in-memory version in the tests, without knowing which.

### 12
Cursor on `total` in the class `Order`, then `gr`. A text search also finds `OrderLine.total`,
comments and SQL.

### 13
`<Space>fS`, `SqliteOrder`, `<Enter>`. The language server needs a Python file to be open already.

### 14
`<Space>fs`, `_to_order`, `<Enter>`. Then `K` on a name.

### 15
`o` to add the line. `]d` jumps to the problem, `<Space>fd` lists them, `u` undoes.

### 16
`<C-a>|` opens a shell beside nvim. `cd python && uv run pytest`. `<C-h>` returns.
`<Space>|`, then `<Space>ff` and `test_service`. Move with `<C-h>` and `<C-l>`.

### 17
Cursor on the line `@dwh/order/w.sql`, then `gf`.

### 18
`gd` on `convert_amount`, `gd` on `get_rate`, `gd` on `w_exchange_rate`. `<C-t>` three times returns.

### 19
`gd` on `ct` goes to `join customer_total ct`. `b` steps onto `customer_total`, `gd` again.

### 20
`<Space>cs`, twice.

### 21
`w.sql`: `gd` on `w_order_&1` → the table. `gr` on `amount_ref` → `pkg_order_&1.insert_order`, filled by
`get_order`, which reads `vf_order_&1`: `gd`. There it is `convert_amount(a.amount, ...)`; `a` is the CTE
`order_amount`, which adds up `v_order_line_&1`, which reads `&2..shop_order_line`. `gd` on that last one
lists usages, because the table belongs to another system.

### 22
Macro, from the `CUSTOMER_NAME` line: `qa`, `0f.a"<Esc>A"<Esc>j`, `q`, then `3@a`.
Block, from the first `p_order` in the list: `<C-v>8je`, `c`, `p_row`, `<Esc>`.

### 23
Cursor on the link, `gd`. On the heading, `gr`. `<C-o>` returns.

### 24
`]c` moves between them, `<Space>gp` shows each. The sort lost its minus sign, so the *worst* customers
come first: `<Space>gr` undoes it, then `:w`. `[c`, `<Space>ga` stages the other.
The tests would have caught it too.

### 25
In the patch: `:vert diffsplit plsql/ods/view/order.sql`, then `]c`. Added: `channel_code`.
Lost: the `where o.is_deleted = 'N'` filter, so deleted orders would return. `:only`, `:diffoff!`.

### 26
On `total` in the class `Order`: `<Space>cr`, `<C-u>`, `grand_total`, `<Enter>`, `:wa`.
`OrderLine.total` stays as it is, because it is a different thing.

### 27
`<Space>fg`, `getLogger`, `<A-a>`, `<Enter>` fills the quickfix list.
`:cdo s/logger = /log = / | update`, then `:cclose`.

### 28
`gr` on `is_first_order` shows every place a column must appear. Go through the list with
`<Space>fr`. Compare your result with `plsql/patch/dwh/order_channel.sql`: a table that already
exists needs a patch too.

### 29
`solutions/` has one answer. Another that passes the tests is just as good.
