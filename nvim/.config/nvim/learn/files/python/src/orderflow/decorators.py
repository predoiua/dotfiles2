"""Reusable behaviour wrapped around functions."""

from __future__ import annotations

import functools
import logging
import time
from collections.abc import Callable

logger = logging.getLogger(__name__)


# [**P, R] are type parameters (Python 3.12). P stands for all the parameters and R
# for the result, so the decorated function keeps its exact signature for the type
# checker and for completion in your editor.
def timed[**P, R](func: Callable[P, R]) -> Callable[P, R]:
    """Log how long each call takes."""

    @functools.wraps(func)  # keeps func's name and docstring on the wrapper
    def wrapper(*args: P.args, **kwargs: P.kwargs) -> R:
        start = time.perf_counter()  # not time.time(): that clock can jump
        try:
            return func(*args, **kwargs)
        finally:
            # finally also runs when func raises, so failures are timed too
            elapsed = time.perf_counter() - start
            logger.debug("%s took %.1f ms", func.__qualname__, elapsed * 1000)

    return wrapper


def retry[**P, R](
    *,
    on: type[Exception] | tuple[type[Exception], ...],
    attempts: int = 3,
    delay: float = 0.1,
    sleep: Callable[[float], None] = time.sleep,
) -> Callable[[Callable[P, R]], Callable[P, R]]:
    """Retry a call that may fail for a moment, waiting longer each time.

    A decorator with arguments has three levels: this one takes the options, the
    next takes the function, and the last one runs on every call. `on` has no
    default on purpose: retrying every exception hides bugs. `sleep` can be
    replaced so that tests do not wait.
    """
    if attempts < 1:
        raise ValueError("attempts must be at least 1")

    def decorator(func: Callable[P, R]) -> Callable[P, R]:
        @functools.wraps(func)
        def wrapper(*args: P.args, **kwargs: P.kwargs) -> R:
            for attempt in range(1, attempts):
                try:
                    return func(*args, **kwargs)
                except on as err:
                    pause = delay * 2 ** (attempt - 1)
                    logger.warning("attempt %d failed (%s), retry in %.2fs", attempt, err, pause)
                    sleep(pause)
            return func(*args, **kwargs)  # last attempt: let the error out

        return wrapper

    return decorator
