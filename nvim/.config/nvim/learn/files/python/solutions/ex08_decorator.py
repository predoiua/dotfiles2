"""Decorators.

Wrap a function to add behaviour. Remember functools.wraps.

Check your answer:  uv run pytest solutions/ex08_decorator.py
"""

import functools
from collections.abc import Callable


def count_calls[**P, R](func: Callable[P, R]) -> Callable[P, R]:
    """Count calls in an attribute `calls` on the returned function."""

    @functools.wraps(func)
    def wrapper(*args: P.args, **kwargs: P.kwargs) -> R:
        wrapper.calls += 1  # type: ignore[attr-defined]
        return func(*args, **kwargs)

    wrapper.calls = 0  # type: ignore[attr-defined]
    return wrapper


def test_count_calls():
    @count_calls
    def add(a: int, b: int = 1) -> int:
        """Add."""
        return a + b

    assert add(1) + add(1, b=2) == 5
    assert add.calls == 2
    assert (add.__name__, add.__doc__) == ("add", "Add.")
