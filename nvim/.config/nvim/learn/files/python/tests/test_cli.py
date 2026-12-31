from pathlib import Path

import pytest

from orderflow.cli import main
from orderflow.config import get_settings

DATA = Path(__file__).parent.parent / "data"


@pytest.fixture(autouse=True)
def temporary_database(tmp_path, monkeypatch):
    # monkeypatch undoes its changes after each test
    monkeypatch.setenv("ORDERFLOW_DB", str(tmp_path / "cli.db"))
    get_settings.cache_clear()
    yield
    get_settings.cache_clear()


def test_load_report_status(capsys):
    assert main(["load", str(DATA / "orders.csv"), str(DATA / "orders.json")]) == 0
    assert main(["report", "--top", "1"]) == 0
    assert "Blue Harbor" in capsys.readouterr().out
    assert main(["status", "A-1004", "paid"]) == 0


def test_failures_set_the_exit_code(capsys):
    assert main(["load", str(DATA / "broken.csv")]) == 1
    assert main(["status", "missing", "paid"]) == 2
    assert "does not exist" in capsys.readouterr().err
