"""Context managers.

Guarantee clean-up with `with`, even when the block fails.

Check your answer:  uv run pytest solutions/ex07_context_manager.py
"""

import os
from collections.abc import Iterator
from contextlib import contextmanager

import pytest


@contextmanager
def environment(name: str, value: str) -> Iterator[None]:
    """Set an environment variable inside the block, then restore what was there."""
    before = os.environ.get(name)
    os.environ[name] = value
    try:
        yield
    finally:
        if before is None:
            del os.environ[name]
        else:
            os.environ[name] = before


def test_environment_is_restored():
    with environment("KATA_VAR", "1"):
        assert os.environ["KATA_VAR"] == "1"
        with environment("KATA_VAR", "2"):
            assert os.environ["KATA_VAR"] == "2"
        assert os.environ["KATA_VAR"] == "1"
    assert "KATA_VAR" not in os.environ


def test_environment_is_restored_after_an_error():
    with pytest.raises(ZeroDivisionError), environment("KATA_VAR", "1"):
        raise ZeroDivisionError
    assert "KATA_VAR" not in os.environ
