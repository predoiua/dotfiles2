from dataclasses import FrozenInstanceError
from decimal import Decimal

import pytest

from orderflow.errors import ValidationError
from orderflow.models import Order, OrderLine, OrderStatus

RAW = {
    "order_id": "A-1",
    "customer": " Acme ",
    "ordered_on": "2026-01-31",
    "lines": [{"sku": "X", "quantity": "3", "unit_price": 0.1}],
}


def test_total_is_exact():
    # With floats this would be 0.30000000000000004
    assert Order.from_mapping(RAW).total == Decimal("0.3")


def test_from_mapping_cleans_and_defaults():
    order = Order.from_mapping(RAW)
    assert order.customer == "Acme"
    assert order.status is OrderStatus.NEW


# One test function, many cases: each is reported separately when it fails
@pytest.mark.parametrize(
    ("change", "message"),
    [
        ({"ordered_on": "31/01/2026"}, "bad value"),
        ({"status": "shiped"}, "bad value"),
        ({"lines": []}, "at least one line"),
        ({"lines": [{"sku": "X", "quantity": 0, "unit_price": 1}]}, "must be positive"),
        ({"lines": [{"sku": "X", "quantity": 1, "unit_price": "free"}]}, "bad value"),
        ({"lines": [{"sku": "X", "quantity": 1}]}, "missing field 'unit_price'"),
    ],
)
def test_bad_input_is_rejected(change, message):
    with pytest.raises(ValidationError, match=message):
        Order.from_mapping(RAW | change)


def test_orders_cannot_be_modified(make_order):
    order = make_order()
    with pytest.raises(FrozenInstanceError):
        order.status = OrderStatus.PAID
    assert order.with_status(OrderStatus.PAID).status is OrderStatus.PAID
    assert order.status is OrderStatus.NEW


def test_negative_price_is_rejected():
    with pytest.raises(ValidationError, match="negative"):
        OrderLine("X", 1, Decimal(-1))
