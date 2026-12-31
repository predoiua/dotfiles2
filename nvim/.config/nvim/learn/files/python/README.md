# orderflow

Loads orders from files, stores them in SQLite, and reports on them.

```bash
cd python
uv run pytest                                   # run the tests
uv run orderflow load data/orders.csv data/orders.json
uv run orderflow report --top 3
uv run orderflow status A-1004 paid
```

## Reading order

Read with `gd` and `<C-o>`, not by opening every file from the top.

| Step | File | Look for |
|---|---|---|
| 1 | [models.py](src/orderflow/models.py) | frozen dataclasses, enums, properties, validation, `Decimal` |
| 2 | [errors.py](src/orderflow/errors.py) | one base exception; `raise ... from err` in `models.py` |
| 3 | [readers.py](src/orderflow/readers.py) | generators, `yield from`, `with`, `match` |
| 4 | [service.py](src/orderflow/service.py) | `defaultdict`, `Counter`, sort keys, `X \| None`, injected repository |
| 5 | [repository.py](src/orderflow/repository.py) | `Protocol`, context managers, safe SQL |
| 6 | [decorators.py](src/orderflow/decorators.py) | `functools.wraps`, decorators with options, generics |
| 7 | [concurrency.py](src/orderflow/concurrency.py) | thread pools, `asyncio.TaskGroup` |
| 8 | [cli.py](src/orderflow/cli.py) | `argparse`, logging setup, exit codes |

Then read `tests/`: fixtures, `parametrize`, `monkeypatch`, and a fake repository.

## Exercises

`exercises/` holds ten small files, each with a gap to fill and tests below it.
Run one with `uv run pytest exercises/ex01_comprehensions.py`.
`solutions/` has one possible answer for each. Try first, compare after.
