"""Read orders from files, one at a time.

Every reader is a generator: it holds one record in memory, not the whole file.
"""

from __future__ import annotations

import csv
import itertools
import json
from collections.abc import Iterable, Iterator
from pathlib import Path
from typing import TypedDict

from orderflow.errors import ReadError, ValidationError
from orderflow.models import Order


class CsvRow(TypedDict):
    """The columns we expect. A TypedDict is a normal dict with checked keys."""

    order_id: str
    customer: str
    ordered_on: str
    status: str
    sku: str
    quantity: str
    unit_price: str


def read_orders(path: Path) -> Iterator[Order]:
    """Pick the reader that fits the file."""
    match path.suffix.lower():
        case ".csv":
            # yield from passes on everything the other generator produces
            yield from read_csv(path)
        case ".json" | ".jsonl":
            yield from read_json_lines(path)
        case other:
            raise ReadError(path.name, 0, f"unsupported file type {other!r}")


def read_json_lines(path: Path) -> Iterator[Order]:
    """One JSON object per line."""
    # `with` closes the file even if parsing fails halfway.
    # Always give the encoding: the default depends on the machine.
    with path.open(encoding="utf-8") as file:
        for number, text in enumerate(file, start=1):
            if not text.strip():
                continue
            try:
                yield Order.from_mapping(json.loads(text))
            except (json.JSONDecodeError, ValidationError) as err:
                raise ReadError(path.name, number, str(err)) from err


def read_csv(path: Path) -> Iterator[Order]:
    """One row per order line; rows of the same order must be next to each other."""
    with path.open(encoding="utf-8", newline="") as file:
        rows: Iterable[CsvRow] = csv.DictReader(file)  # type: ignore[assignment]
        # groupby only joins *neighbouring* rows with an equal key.
        groups = itertools.groupby(rows, key=lambda row: row["order_id"])
        for number, (_, group) in enumerate(groups, start=1):
            order_rows = list(group)  # the group is a one-shot iterator
            first = order_rows[0]
            try:
                yield Order.from_mapping({**first, "lines": order_rows})
            except ValidationError as err:
                raise ReadError(path.name, number, str(err)) from err
