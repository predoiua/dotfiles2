"""Settings, read once from environment variables."""

from __future__ import annotations

import os
from collections.abc import Mapping
from dataclasses import dataclass
from functools import cache
from pathlib import Path

from orderflow.errors import ConfigError


@dataclass(frozen=True, slots=True)
class Settings:
    database: Path
    log_level: str
    workers: int

    @classmethod
    def from_env(cls, env: Mapping[str, str]) -> Settings:
        """Takes the environment as an argument, so tests can pass a plain dict."""
        raw_workers = env.get("ORDERFLOW_WORKERS", "4")
        try:
            workers = int(raw_workers)
        except ValueError as err:
            raise ConfigError(f"ORDERFLOW_WORKERS must be a number, got {raw_workers!r}") from err
        if workers < 1:
            raise ConfigError("ORDERFLOW_WORKERS must be at least 1")
        return cls(
            database=Path(env.get("ORDERFLOW_DB", "orders.db")).expanduser(),
            log_level=env.get("ORDERFLOW_LOG_LEVEL", "INFO").upper(),
            workers=workers,
        )


@cache
def get_settings() -> Settings:
    """Settings for this process.

    @cache on a function without arguments gives a lazy singleton: nothing is read
    at import time, and every later call returns the same object.
    """
    return Settings.from_env(os.environ)
