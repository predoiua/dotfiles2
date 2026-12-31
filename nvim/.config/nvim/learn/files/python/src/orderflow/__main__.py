"""Lets you run the package itself: `python -m orderflow`."""

import sys

from orderflow.cli import main

if __name__ == "__main__":
    sys.exit(main())
