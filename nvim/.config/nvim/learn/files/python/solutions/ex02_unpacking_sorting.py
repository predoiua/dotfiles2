"""Unpacking and sorting.

Tuple unpacking, sorted() with a key, and slicing.

Check your answer:  uv run pytest solutions/ex02_unpacking_sorting.py
"""


def podium(scores: dict[str, int]) -> list[tuple[int, str]]:
    """The best three as (rank, name): highest score first, equal scores by name."""
    ranked = sorted(scores.items(), key=lambda item: (-item[1], item[0]))
    return [(rank, name) for rank, (name, _) in enumerate(ranked[:3], start=1)]


def test_podium():
    scores = {"Mia": 7, "Ana": 9, "Bob": 7, "Leo": 1}
    assert podium(scores) == [(1, "Ana"), (2, "Bob"), (3, "Mia")]
    assert podium({}) == []
