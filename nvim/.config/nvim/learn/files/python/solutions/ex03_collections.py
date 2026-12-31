"""defaultdict and Counter.

Group and count without checking whether a key exists.

Check your answer:  uv run pytest solutions/ex03_collections.py
"""

from collections import Counter, defaultdict
from collections.abc import Iterable


def group_by_country(people: Iterable[tuple[str, str]]) -> dict[str, list[str]]:
    """From (name, country) pairs, map each country to its names, in input order."""
    groups: defaultdict[str, list[str]] = defaultdict(list)
    for name, country in people:
        groups[country].append(name)
    return dict(groups)


def most_common_word(text: str) -> str:
    """The most frequent word, ignoring case."""
    return Counter(text.lower().split()).most_common(1)[0][0]


def test_group_by_country():
    people = [("Ana", "RO"), ("Bo", "SE"), ("Ion", "RO")]
    assert group_by_country(people) == {"RO": ["Ana", "Ion"], "SE": ["Bo"]}


def test_most_common_word():
    assert most_common_word("The cat and the hat") == "the"
