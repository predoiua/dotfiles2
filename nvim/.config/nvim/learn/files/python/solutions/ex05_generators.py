"""Generators.

Handle a long stream piece by piece with yield.

Check your answer:  uv run pytest solutions/ex05_generators.py
"""

from collections.abc import Iterable, Iterator
from itertools import count


def batches[T](items: Iterable[T], size: int) -> Iterator[list[T]]:
    """Yield lists of `size` items; the last one may be shorter. Must stay lazy."""
    batch: list[T] = []
    for item in items:
        batch.append(item)
        if len(batch) == size:
            yield batch
            batch = []
    if batch:
        yield batch


def test_batches():
    assert list(batches("abcde", 2)) == [["a", "b"], ["c", "d"], ["e"]]
    assert list(batches([], 2)) == []


def test_batches_is_lazy():
    assert next(batches(count(), 3)) == [0, 1, 2]  # count() never ends
