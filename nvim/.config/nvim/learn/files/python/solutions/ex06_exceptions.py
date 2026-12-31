"""Exceptions.

Catch narrowly, and raise your own error while keeping the cause.

Check your answer:  uv run pytest solutions/ex06_exceptions.py
"""

import pytest


class PriceError(Exception):
    """A price that cannot be used."""


def parse_price(text: str) -> float:
    """Turn "1 234,50" into 1234.5. Raise PriceError, caused by the ValueError, if not a number."""
    try:
        return float(text.replace(" ", "").replace(",", "."))
    except ValueError as err:
        raise PriceError(f"not a price: {text!r}") from err


def test_parse_price():
    assert parse_price("1 234,50") == 1234.5


def test_parse_price_keeps_the_cause():
    with pytest.raises(PriceError, match="abc") as caught:
        parse_price("abc")
    assert isinstance(caught.value.__cause__, ValueError)
