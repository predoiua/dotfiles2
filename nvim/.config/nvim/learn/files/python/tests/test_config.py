from pathlib import Path

import pytest

from orderflow.config import Settings
from orderflow.errors import ConfigError


def test_defaults():
    assert Settings.from_env({}) == Settings(Path("orders.db"), "INFO", 4)


@pytest.mark.parametrize("workers", ["many", "0", "-1"])
def test_bad_workers(workers):
    with pytest.raises(ConfigError):
        Settings.from_env({"ORDERFLOW_WORKERS": workers})
