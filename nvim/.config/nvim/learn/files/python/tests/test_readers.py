from pathlib import Path

import pytest

from orderflow.errors import ReadError
from orderflow.readers import read_orders

DATA = Path(__file__).parent.parent / "data"


def test_csv_rows_are_grouped_into_orders():
    orders = list(read_orders(DATA / "orders.csv"))
    assert [o.order_id for o in orders] == ["A-1001", "A-1002", "A-1003", "A-1004", "A-1005"]
    assert len(orders[0].lines) == 2


def test_json_lines(tmp_path):  # tmp_path: a fresh folder for every test
    file = tmp_path / "one.json"
    line = (
        '{"order_id": "J", "customer": "Å", "ordered_on": "2026-01-01",'
        ' "lines": [{"sku": "X", "quantity": 1, "unit_price": "2"}]}'
    )
    file.write_text(f"\n{line}\n", encoding="utf-8")
    assert [o.customer for o in read_orders(file)] == ["Å"]


def test_error_tells_where(tmp_path):
    file = tmp_path / "bad.json"
    file.write_text("{}\n", encoding="utf-8")
    with pytest.raises(ReadError) as caught:
        list(read_orders(file))
    assert (caught.value.source, caught.value.line) == ("bad.json", 1)


def test_unknown_type(tmp_path):
    with pytest.raises(ReadError, match="unsupported"):
        list(read_orders(tmp_path / "orders.xml"))
