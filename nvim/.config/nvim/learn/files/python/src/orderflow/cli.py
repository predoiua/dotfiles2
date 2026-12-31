"""The command line. Thin on purpose: read arguments, call the service, print."""

from __future__ import annotations

import argparse
import logging
import sys
from collections.abc import Sequence
from pathlib import Path

from orderflow.concurrency import read_many
from orderflow.config import get_settings
from orderflow.errors import OrderflowError
from orderflow.models import OrderStatus
from orderflow.repository import SqliteOrderRepository
from orderflow.service import OrderService


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(prog="orderflow", description="Load and report on orders")
    parser.add_argument("--db", type=Path, help="database file (default: $ORDERFLOW_DB)")
    commands = parser.add_subparsers(dest="command", required=True)

    load = commands.add_parser("load", help="load order files (.csv, .json)")
    load.add_argument("files", nargs="+", type=Path)
    load.add_argument("--skip-cancelled", action="store_true")

    report = commands.add_parser("report", help="show the best customers")
    report.add_argument("--top", type=int, default=5)

    status = commands.add_parser("status", help="change the status of an order")
    status.add_argument("order_id")
    status.add_argument("status", type=OrderStatus, choices=list(OrderStatus))
    return parser


def run(args: argparse.Namespace, service: OrderService, workers: int) -> int:
    match args.command:
        case "load":
            orders, errors = read_many(args.files, workers=workers)
            saved = service.import_orders(orders, skip_cancelled=args.skip_cancelled)
            print(f"loaded {saved} orders, {len(errors)} file(s) failed")
            return 1 if errors else 0
        case "report":
            for rank, (customer, revenue) in enumerate(service.top_customers(args.top), start=1):
                print(f"{rank}. {customer:<20}{revenue:>12,.2f}")
        case "status":
            order = service.change_status(args.order_id, args.status)
            print(f"order {order.order_id} is now {order.status}")
    return 0


def main(argv: Sequence[str] | None = None) -> int:
    """Returns the exit code: 0 is success, anything else tells the shell it failed."""
    args = build_parser().parse_args(argv)
    try:
        settings = get_settings()
        # Configure logging once, here. Library modules only ask for a logger.
        logging.basicConfig(
            level=settings.log_level, format="%(asctime)s %(levelname)s %(name)s: %(message)s"
        )
        service = OrderService(SqliteOrderRepository(args.db or settings.database))
        return run(args, service, settings.workers)
    except OrderflowError as err:
        # Expected failures: one clear line. Bugs still show a full traceback.
        print(f"error: {err}", file=sys.stderr)
        return 2
