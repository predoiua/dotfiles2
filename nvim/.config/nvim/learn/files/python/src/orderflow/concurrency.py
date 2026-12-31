"""Do slow, waiting work at the same time.

Rule of thumb: threads or asyncio for waiting (files, network, database), processes
for heavy calculation. Use threads with ordinary blocking code, and asyncio when the
libraries you call are async.
"""

from __future__ import annotations

import asyncio
import logging
from collections.abc import Awaitable, Callable, Iterable, Sequence
from concurrent.futures import ThreadPoolExecutor, as_completed
from decimal import Decimal
from pathlib import Path

from orderflow.errors import OrderflowError, ReadError
from orderflow.models import Order
from orderflow.readers import read_orders

logger = logging.getLogger(__name__)

type RateFetcher = Callable[[str], Awaitable[Decimal]]


def read_many(paths: Iterable[Path], *, workers: int = 4) -> tuple[list[Order], list[ReadError]]:
    """Read files in parallel. One broken file does not stop the others."""
    orders: list[Order] = []
    errors: list[ReadError] = []
    # Leaving the `with` block waits for every thread to finish
    with ThreadPoolExecutor(max_workers=workers) as pool:
        # A generator does its work when consumed, so list() must run in the thread
        futures = {pool.submit(lambda p: list(read_orders(p)), path): path for path in paths}
        for future in as_completed(futures):
            try:
                orders.extend(future.result())  # re-raises the thread's exception here
            except ReadError as err:
                logger.error("skipping %s: %s", futures[future], err)
                errors.append(err)
    # Threads finish in any order; sorting makes the result repeatable
    orders.sort(key=lambda order: (order.ordered_on, order.order_id))
    return orders, errors


async def fetch_rates(
    currencies: Sequence[str], fetch: RateFetcher, *, limit: int = 5, timeout: float = 2.0
) -> dict[str, Decimal]:
    """Ask for many exchange rates at once, at most `limit` at the same moment."""
    semaphore = asyncio.Semaphore(limit)

    async def fetch_one(currency: str) -> Decimal:
        async with semaphore, asyncio.timeout(timeout):
            return await fetch(currency)

    try:
        # A TaskGroup waits for all its tasks. If one fails, it cancels the others:
        # no forgotten task keeps running in the background.
        async with asyncio.TaskGroup() as group:
            tasks = {currency: group.create_task(fetch_one(currency)) for currency in currencies}
    except* TimeoutError as err:  # except* because several tasks can fail together
        raise OrderflowError(f"{len(err.exceptions)} rate request(s) timed out") from err
    return {currency: task.result() for currency, task in tasks.items()}
