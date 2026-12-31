"""Business rules: what can be done with orders, and what we report about them."""

from __future__ import annotations

import logging
from collections import Counter, defaultdict
from collections.abc import Iterable
from decimal import Decimal
from itertools import islice
from typing import NamedTuple

from orderflow.errors import ValidationError
from orderflow.models import Order, OrderStatus
from orderflow.repository import OrderRepository

# One logger per module, named after it, so levels can be set per module.
logger = logging.getLogger(__name__)

# Which status may follow which. Data instead of a chain of if/elif: easy to read,
# easy to test, easy to extend.
TRANSITIONS: dict[OrderStatus, frozenset[OrderStatus]] = {
    OrderStatus.NEW: frozenset({OrderStatus.PAID, OrderStatus.CANCELLED}),
    OrderStatus.PAID: frozenset({OrderStatus.SHIPPED, OrderStatus.CANCELLED}),
    OrderStatus.SHIPPED: frozenset(),
    OrderStatus.CANCELLED: frozenset(),
}


class CustomerRevenue(NamedTuple):
    """A light, immutable record. Can be unpacked: `customer, revenue = row`."""

    customer: str
    revenue: Decimal


class OrderService:
    def __init__(self, repository: OrderRepository) -> None:
        # Dependency injection: the caller decides which repository we use.
        self._repository = repository

    def import_orders(self, orders: Iterable[Order], *, skip_cancelled: bool = False) -> int:
        """Store orders. The `*` forces callers to write skip_cancelled=True, which
        reads better than a mysterious bare True."""
        wanted = (
            order
            for order in orders
            if not (skip_cancelled and order.status is OrderStatus.CANCELLED)
        )
        saved = self._repository.save_all(wanted)
        logger.info("imported %d orders", saved)
        return saved

    def change_status(self, order_id: str, status: OrderStatus) -> Order:
        order = self._repository.get(order_id)
        if status not in TRANSITIONS[order.status]:
            raise ValidationError(f"order {order_id}: cannot go from {order.status} to {status}")
        updated = order.with_status(status)
        self._repository.save_all([updated])
        return updated

    def top_customers(self, limit: int = 5) -> list[CustomerRevenue]:
        """Customers with the highest revenue, cancelled orders left out."""
        revenue: defaultdict[str, Decimal] = defaultdict(Decimal)  # missing keys start at 0
        for order in self._active_orders():
            revenue[order.customer] += order.total
        # Sort by revenue descending, then by name: a tuple key gives both.
        ranked = sorted(revenue.items(), key=lambda item: (-item[1], item[0]))
        return [CustomerRevenue(*item) for item in islice(ranked, limit)]

    def units_by_sku(self) -> Counter[str]:
        units: Counter[str] = Counter()
        for order in self._active_orders():
            for line in order.lines:
                units[line.sku] += line.quantity
        return units

    def largest_order(self, customer: str | None = None) -> Order | None:
        """The return type says it: there may be no orders, so callers must check."""
        orders = self._active_orders(customer=customer)
        return max(orders, key=lambda order: order.total, default=None)

    def count_by_status(self) -> dict[OrderStatus, int]:
        counts = Counter(order.status for order in self._repository.list_all())
        # A dict comprehension over the enum includes statuses with no orders
        return {status: counts[status] for status in OrderStatus}

    def _active_orders(self, *, customer: str | None = None) -> list[Order]:
        return [
            order
            for order in self._repository.list_all(customer=customer)
            if order.status is not OrderStatus.CANCELLED
        ]
