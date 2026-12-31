"""Dataclasses.

A frozen dataclass with validation and a computed property.

Replace the class below: make it a frozen dataclass with fields `start` and `end`,
raise ValueError when end is before start, and add a property `days` counting both ends.

Check your answer:  uv run pytest exercises/ex04_dataclass.py
"""

from dataclasses import dataclass
from datetime import date

import pytest


class Period:
    pass


def test_period():
    period = Period(date(2026, 1, 1), date(2026, 1, 31))
    assert period.days == 31
    assert period == Period(date(2026, 1, 1), date(2026, 1, 31))
    with pytest.raises(AttributeError):
        period.start = date(2025, 1, 1)


def test_period_rejects_wrong_order():
    with pytest.raises(ValueError, match="before"):
        Period(date(2026, 1, 2), date(2026, 1, 1))
