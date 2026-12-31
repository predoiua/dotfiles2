"""Comprehensions.

Build lists, dicts and sets from other data in one readable expression.

Check your answer:  uv run pytest solutions/ex01_comprehensions.py
"""


def paid_totals(orders: list[dict]) -> dict[str, float]:
    """Map order id to total, only for orders whose status is "paid".

    >>> paid_totals([{"id": "A", "status": "paid", "total": 5.0}])
    {'A': 5.0}
    """
    return {order["id"]: order["total"] for order in orders if order["status"] == "paid"}


def test_paid_totals():
    orders = [
        {"id": "A", "status": "paid", "total": 5.0},
        {"id": "B", "status": "new", "total": 7.0},
        {"id": "C", "status": "paid", "total": 1.5},
    ]
    assert paid_totals(orders) == {"A": 5.0, "C": 1.5}
    assert paid_totals([]) == {}
