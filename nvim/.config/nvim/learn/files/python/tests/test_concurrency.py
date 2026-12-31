import asyncio
from decimal import Decimal
from pathlib import Path

import pytest

from orderflow.concurrency import fetch_rates, read_many
from orderflow.errors import OrderflowError

DATA = Path(__file__).parent.parent / "data"


def test_read_many_keeps_going():
    orders, errors = read_many([DATA / "orders.json", DATA / "broken.csv", DATA / "orders.csv"])
    assert [o.order_id for o in orders][:2] == ["A-1001", "A-1002"]
    assert len(orders) == 7
    assert [e.source for e in errors] == ["broken.csv"]


async def fake_rate(currency: str) -> Decimal:
    await asyncio.sleep(10 if currency == "SLOW" else 0)
    return Decimal(len(currency))


def test_fetch_rates():
    assert asyncio.run(fetch_rates(["EUR", "SEK"], fake_rate)) == {"EUR": 3, "SEK": 3}


def test_fetch_rates_times_out():
    with pytest.raises(OrderflowError, match=r"1 rate request"):
        asyncio.run(fetch_rates(["EUR", "SLOW"], fake_rate, timeout=0.01))
