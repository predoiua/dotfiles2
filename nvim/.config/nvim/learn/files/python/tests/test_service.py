from decimal import Decimal

import pytest

from orderflow.errors import ValidationError
from orderflow.models import OrderStatus
from orderflow.service import OrderService


@pytest.fixture
def service(repository, make_order):
    repository.save_all(
        [
            make_order("1", "Beta", "50"),
            make_order("2", "Acme", "30", quantity=2),
            make_order("3", "Zeta", "50"),
            make_order("4", "Beta", "999", status=OrderStatus.CANCELLED),
        ]
    )
    return OrderService(repository)


def test_top_customers_skips_cancelled_and_breaks_ties_by_name(service):
    assert service.top_customers(limit=2) == [("Acme", Decimal(60)), ("Beta", Decimal(50))]


def test_largest_order(service):
    assert service.largest_order().order_id == "2"
    assert service.largest_order("Nobody") is None


def test_counts(service):
    assert service.units_by_sku() == {"SKU-1": 4}
    assert service.count_by_status()[OrderStatus.SHIPPED] == 0


def test_status_rules(service):
    assert service.change_status("1", OrderStatus.PAID).status is OrderStatus.PAID
    with pytest.raises(ValidationError, match="cannot go from cancelled"):
        service.change_status("4", OrderStatus.PAID)


def test_import_can_skip_cancelled(repository, make_order):
    orders = [make_order("1"), make_order("2", status=OrderStatus.CANCELLED)]
    assert OrderService(repository).import_orders(orders, skip_cancelled=True) == 1
