"""The business objects. No files, no database, no printing in here."""

from __future__ import annotations

from collections.abc import Mapping
from dataclasses import dataclass, replace
from datetime import date
from decimal import Decimal, InvalidOperation
from enum import StrEnum
from typing import Any, Self

from orderflow.errors import ValidationError


class OrderStatus(StrEnum):
    """Allowed states. A StrEnum member *is* a str, so it stores and prints cleanly.

    An enum turns a typo such as "shiped" into an immediate error; a plain string
    would travel silently into the database.
    """

    NEW = "new"
    PAID = "paid"
    SHIPPED = "shipped"
    CANCELLED = "cancelled"

    @property
    def is_open(self) -> bool:
        return self in (OrderStatus.NEW, OrderStatus.PAID)


# frozen=True: instances cannot be changed, so sharing them between functions and
#              threads is safe, and they can be dict keys.
# slots=True:  less memory, and assigning to a misspelled attribute fails.
@dataclass(frozen=True, slots=True)
class OrderLine:
    sku: str
    quantity: int
    unit_price: Decimal

    def __post_init__(self) -> None:
        # Validate at the edge: once an OrderLine exists, it is known to be valid.
        if self.quantity <= 0:
            raise ValidationError(f"{self.sku}: quantity must be positive, got {self.quantity}")
        if self.unit_price < 0:
            raise ValidationError(f"{self.sku}: price cannot be negative, got {self.unit_price}")

    @property
    def total(self) -> Decimal:
        return self.quantity * self.unit_price


@dataclass(frozen=True, slots=True)
class Order:
    order_id: str
    customer: str
    ordered_on: date
    lines: tuple[OrderLine, ...]  # a tuple, because a list could still be modified
    status: OrderStatus = OrderStatus.NEW

    def __post_init__(self) -> None:
        if not self.lines:
            raise ValidationError(f"order {self.order_id}: needs at least one line")

    @property
    def total(self) -> Decimal:
        # sum() starts from int 0; the explicit start keeps the result a Decimal
        return sum((line.total for line in self.lines), start=Decimal(0))

    def with_status(self, status: OrderStatus) -> Order:
        """Return a changed copy; frozen objects are never edited in place."""
        return replace(self, status=status)

    @classmethod
    def from_mapping(cls, raw: Mapping[str, Any]) -> Self:
        """Build an order from untrusted data (JSON, CSV, an API).

        An alternative constructor as a classmethod keeps parsing out of __init__,
        and using `cls` instead of `Order` makes it work for subclasses.
        """
        try:
            return cls(
                order_id=str(raw["order_id"]),
                customer=str(raw["customer"]).strip(),
                ordered_on=date.fromisoformat(raw["ordered_on"]),
                lines=tuple(
                    OrderLine(
                        sku=str(line["sku"]),
                        quantity=int(line["quantity"]),
                        # Through str: Decimal(0.1) would copy the float's error
                        unit_price=Decimal(str(line["unit_price"])),
                    )
                    for line in raw["lines"]
                ),
                status=OrderStatus(raw.get("status", OrderStatus.NEW)),
            )
        except KeyError as err:
            # `from err` keeps the original error in the traceback
            raise ValidationError(f"missing field {err}") from err
        except (ValueError, TypeError, InvalidOperation) as err:
            raise ValidationError(f"bad value: {err}") from err
