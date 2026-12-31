"""Unpacking and sorting.

Tuple unpacking, sorted() with a key, and slicing.

Check your answer:  uv run pytest exercises/ex02_unpacking_sorting.py
"""


def podium(scores: dict[str, int]) -> list[tuple[int, str]]:
    """The best three as (rank, name): highest score first, equal scores by name."""
    raise NotImplementedError("your code here")


def test_podium():
    scores = {"Mia": 7, "Ana": 9, "Bob": 7, "Leo": 1}
    assert podium(scores) == [(1, "Ana"), (2, "Bob"), (3, "Mia")]
    assert podium({}) == []
