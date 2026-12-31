import pytest

from orderflow.errors import OrderNotFoundError
from orderflow.models import OrderStatus
from orderflow.repository import SqliteOrderRepository


@pytest.fixture
def sqlite(tmp_path):
    return SqliteOrderRepository(tmp_path / "test.db")


def test_round_trip(sqlite, make_order):
    order = make_order(customer="O'Brien", price="0.10")
    assert sqlite.save_all([order]) == 1
    assert sqlite.get("T-1") == order


def test_saving_twice_replaces(sqlite, make_order):
    sqlite.save_all([make_order()])
    sqlite.save_all([make_order(status=OrderStatus.PAID)])
    assert [o.status for o in sqlite.list_all()] == [OrderStatus.PAID]


def test_failed_batch_saves_nothing(sqlite, make_order):
    good, bad = make_order("G"), make_order("B")
    object.__setattr__(bad, "customer", None)  # break a frozen object, tests only
    with pytest.raises(Exception, match="NOT NULL"):
        sqlite.save_all([good, bad])
    assert sqlite.list_all() == []


def test_filter_and_missing(sqlite, make_order):
    sqlite.save_all([make_order("1", "Acme"), make_order("2", "Other")])
    assert [o.order_id for o in sqlite.list_all(customer="Other")] == ["2"]
    with pytest.raises(OrderNotFoundError):
        sqlite.get("nope")
