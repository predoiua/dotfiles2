import pytest

from orderflow.decorators import retry, timed


def test_retry_waits_longer_each_time():
    pauses, calls = [], []

    @retry(on=ConnectionError, attempts=3, delay=1, sleep=pauses.append)
    def flaky():
        """Docs survive."""
        calls.append(1)
        if len(calls) < 3:
            raise ConnectionError
        return "ok"

    assert flaky() == "ok"
    assert pauses == [1, 2]
    assert (flaky.__name__, flaky.__doc__) == ("flaky", "Docs survive.")


def test_retry_gives_up_and_ignores_other_errors():
    calls = []

    @retry(on=ConnectionError, attempts=2, sleep=lambda _: None)
    def broken(error):
        calls.append(error)
        raise error

    with pytest.raises(ConnectionError):
        broken(ConnectionError())
    assert len(calls) == 2
    with pytest.raises(KeyError):
        broken(KeyError())
    assert len(calls) == 3


def test_timed_logs(caplog):
    with caplog.at_level("DEBUG"):
        assert timed(max)(1, 2) == 2
    assert "max took" in caplog.text
