"""Fixtures: pytest passes them to any test that names them as an argument."""

from __future__ import annotations

from collections.abc import Callable, Iterable
from datetime import date
from decimal import Decimal

import pytest

from orderflow.errors import OrderNotFoundError
from orderflow.models import Order, OrderLine, OrderStatus


class InMemoryRepository:
    """A fake. It fits the OrderRepository protocol without inheriting from it."""

    def __init__(self) -> None:
        self.orders: dict[str, Order] = {}

    def save_all(self, orders: Iterable[Order]) -> int:
        before = list(orders)
        self.orders.update({order.order_id: order for order in before})
        return len(before)

    def get(self, order_id: str) -> Order:
        try:
            return self.orders[order_id]
        except KeyError:
            raise OrderNotFoundError(order_id) from None

    def list_all(self, *, customer: str | None = None) -> list[Order]:
        return [o for o in self.orders.values() if customer is None or o.customer == customer]


type OrderFactory = Callable[..., Order]


@pytest.fixture
def make_order() -> OrderFactory:
    """A factory with defaults: each test writes only the values it cares about."""

    def factory(
        order_id: str = "T-1",
        customer: str = "Acme",
        price: str = "10.00",
        quantity: int = 1,
        status: OrderStatus = OrderStatus.NEW,
    ) -> Order:
        line = OrderLine("SKU-1", quantity, Decimal(price))
        return Order(order_id, customer, date(2026, 1, 1), (line,), status)

    return factory


@pytest.fixture
def repository() -> InMemoryRepository:
    return InMemoryRepository()
