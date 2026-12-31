"""asyncio.

Wait for several slow things at the same time.

Check your answer:  uv run pytest exercises/ex10_async.py
"""

import asyncio
import time
from collections.abc import Awaitable, Callable, Sequence


async def fetch_all[T](keys: Sequence[str], fetch: Callable[[str], Awaitable[T]]) -> list[T]:
    """Call fetch(key) for every key concurrently; results in the order of `keys`.

    Use asyncio.TaskGroup.
    """
    raise NotImplementedError("your code here")


def test_fetch_all_runs_together():
    async def slow_upper(key: str) -> str:
        await asyncio.sleep(0.1)
        return key.upper()

    start = time.perf_counter()
    assert asyncio.run(fetch_all(["a", "b", "c"], slow_upper)) == ["A", "B", "C"]
    assert time.perf_counter() - start < 0.25  # one after another would take 0.3
