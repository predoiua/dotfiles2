"""Dataclasses.

A frozen dataclass with validation and a computed property.

Replace the class below: make it a frozen dataclass with fields `start` and `end`,
raise ValueError when end is before start, and add a property `days` counting both ends.

Check your answer:  uv run pytest solutions/ex04_dataclass.py
"""

from dataclasses import dataclass
from datetime import date

import pytest


@dataclass(frozen=True)
class Period:
    start: date
    end: date

    def __post_init__(self) -> None:
        if self.end < self.start:
            raise ValueError("end is before start")

    @property
    def days(self) -> int:
        return (self.end - self.start).days + 1


def test_period():
    period = Period(date(2026, 1, 1), date(2026, 1, 31))
    assert period.days == 31
    assert period == Period(date(2026, 1, 1), date(2026, 1, 31))
    with pytest.raises(AttributeError):
        period.start = date(2025, 1, 1)


def test_period_rejects_wrong_order():
    with pytest.raises(ValueError, match="before"):
        Period(date(2026, 1, 2), date(2026, 1, 1))
