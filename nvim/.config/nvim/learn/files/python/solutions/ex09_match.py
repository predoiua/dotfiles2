"""Structural pattern matching.

Take apart nested data by its shape with match/case.

Check your answer:  uv run pytest solutions/ex09_match.py
"""

import pytest


def describe(event: dict) -> str:
    """Describe an event, using one `match` statement:

    {"type": "order", "id": "A"}             -> "order A"
    {"type": "refund", "amount": 5}          -> "refund of 5"      (only if amount > 0)
    {"type": "batch", "events": [e1, ...]}   -> "batch of N"
    anything else                            -> "unknown"
    """
    match event:
        case {"type": "order", "id": str(order_id)}:
            return f"order {order_id}"
        case {"type": "refund", "amount": int(amount)} if amount > 0:
            return f"refund of {amount}"
        case {"type": "batch", "events": [*events]}:
            return f"batch of {len(events)}"
        case _:
            return "unknown"


@pytest.mark.parametrize(
    ("event", "expected"),
    [
        ({"type": "order", "id": "A", "extra": 1}, "order A"),
        ({"type": "refund", "amount": 5}, "refund of 5"),
        ({"type": "refund", "amount": 0}, "unknown"),
        ({"type": "batch", "events": [{}, {}]}, "batch of 2"),
        ({}, "unknown"),
    ],
)
def test_describe(event, expected):
    assert describe(event) == expected
