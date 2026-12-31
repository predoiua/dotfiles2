"""defaultdict and Counter.

Group and count without checking whether a key exists.

Check your answer:  uv run pytest exercises/ex03_collections.py
"""

from collections import Counter, defaultdict
from collections.abc import Iterable


def group_by_country(people: Iterable[tuple[str, str]]) -> dict[str, list[str]]:
    """From (name, country) pairs, map each country to its names, in input order."""
    raise NotImplementedError("your code here")


def most_common_word(text: str) -> str:
    """The most frequent word, ignoring case."""
    raise NotImplementedError("your code here")


def test_group_by_country():
    people = [("Ana", "RO"), ("Bo", "SE"), ("Ion", "RO")]
    assert group_by_country(people) == {"RO": ["Ana", "Ion"], "SE": ["Bo"]}


def test_most_common_word():
    assert most_common_word("The cat and the hat") == "the"
