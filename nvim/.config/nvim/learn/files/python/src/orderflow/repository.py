"""Where orders are stored.

`OrderRepository` says what the rest of the code needs. `SqliteOrderRepository` is
one way to provide it. The service only knows the first, so tests can use a simple
in-memory version and the database can change without touching the business code.
"""

from __future__ import annotations

import sqlite3
from collections.abc import Iterable, Iterator
from contextlib import closing, contextmanager
from datetime import date
from decimal import Decimal
from itertools import groupby
from pathlib import Path
from typing import Protocol

from orderflow.decorators import retry, timed
from orderflow.errors import OrderNotFoundError
from orderflow.models import Order, OrderLine, OrderStatus

SCHEMA = """
create table if not exists orders (
    order_id   text primary key
  , customer   text not null
  , ordered_on text not null
  , status     text not null
);
create table if not exists order_lines (
    order_id   text    not null references orders (order_id) on delete cascade
  , line_no    integer not null
  , sku        text    not null
  , quantity   integer not null
  , unit_price text    not null -- text, because SQLite has no exact decimal type
  , primary key (order_id, line_no)
);
"""

SELECT_ORDERS = """
select o.order_id, o.customer, o.ordered_on, o.status, l.sku, l.quantity, l.unit_price
from orders o
join order_lines l on l.order_id = o.order_id
"""


class OrderRepository(Protocol):
    """Any class with these methods fits; it does not have to inherit from this one."""

    def save_all(self, orders: Iterable[Order]) -> int: ...

    def get(self, order_id: str) -> Order: ...

    def list_all(self, *, customer: str | None = None) -> list[Order]: ...


class SqliteOrderRepository:
    def __init__(self, path: Path | str) -> None:
        self._path = path
        with self._transaction() as connection:
            connection.executescript(SCHEMA)

    @contextmanager
    def _transaction(self) -> Iterator[sqlite3.Connection]:
        """Everything inside the `with` block is saved together, or not at all."""
        # `with connection` commits or rolls back but does not close: closing() does.
        with closing(sqlite3.connect(self._path)) as connection:
            connection.row_factory = sqlite3.Row
            connection.execute("pragma foreign_keys = on")
            with connection:
                yield connection

    @timed
    @retry(on=sqlite3.OperationalError)  # "database is locked" usually passes
    def save_all(self, orders: Iterable[Order]) -> int:
        """Insert or replace orders. Returns how many were saved."""
        batch = list(orders)  # a retry must not find a half-used generator
        with self._transaction() as connection:
            for order in batch:
                self._save(connection, order)
        return len(batch)

    def _save(self, connection: sqlite3.Connection, order: Order) -> None:
        # Always pass values as parameters. Building SQL with f-strings breaks on
        # names like O'Brien and opens the door to SQL injection.
        connection.execute("delete from orders where order_id = ?", (order.order_id,))
        connection.execute(
            "insert into orders (order_id, customer, ordered_on, status) values (?, ?, ?, ?)",
            (order.order_id, order.customer, order.ordered_on.isoformat(), order.status),
        )
        connection.executemany(
            "insert into order_lines (order_id, line_no, sku, quantity, unit_price)"
            " values (?, ?, ?, ?, ?)",
            [
                (order.order_id, number, line.sku, line.quantity, str(line.unit_price))
                for number, line in enumerate(order.lines, start=1)
            ],
        )

    def get(self, order_id: str) -> Order:
        with self._transaction() as connection:
            rows = connection.execute(
                f"{SELECT_ORDERS} where o.order_id = ? order by l.line_no", (order_id,)
            ).fetchall()
        if not rows:
            raise OrderNotFoundError(order_id)
        return _to_order(rows)

    def list_all(self, *, customer: str | None = None) -> list[Order]:
        with self._transaction() as connection:
            rows = connection.execute(
                f"{SELECT_ORDERS} where ? is null or o.customer = ?"
                " order by o.ordered_on, o.order_id, l.line_no",
                (customer, customer),
            ).fetchall()
        return [_to_order(list(group)) for _, group in groupby(rows, key=lambda r: r["order_id"])]


def _to_order(rows: list[sqlite3.Row]) -> Order:
    first = rows[0]
    return Order(
        order_id=first["order_id"],
        customer=first["customer"],
        ordered_on=date.fromisoformat(first["ordered_on"]),
        lines=tuple(
            OrderLine(row["sku"], row["quantity"], Decimal(row["unit_price"])) for row in rows
        ),
        status=OrderStatus(first["status"]),
    )
