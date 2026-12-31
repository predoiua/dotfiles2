"""Exceptions raised by orderflow.

One base class lets callers write `except OrderflowError` to catch everything we
raise on purpose, while real bugs (TypeError, KeyError, ...) still surface.
"""


class OrderflowError(Exception):
    """Base class for every expected failure in this package."""


class ConfigError(OrderflowError):
    """A setting is missing or has an unusable value."""


class ValidationError(OrderflowError):
    """Input data breaks a business rule."""


class ReadError(OrderflowError):
    """An input file cannot be read or parsed.

    Extra attributes keep the details available to code, not only inside the text.
    """

    def __init__(self, source: str, line: int, reason: str) -> None:
        super().__init__(f"{source}, record {line}: {reason}")
        self.source = source
        self.line = line
        self.reason = reason


class OrderNotFoundError(OrderflowError):
    """No order has the requested id."""

    def __init__(self, order_id: str) -> None:
        super().__init__(f"order {order_id!r} does not exist")
        self.order_id = order_id
