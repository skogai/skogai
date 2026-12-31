#!/usr/bin/env python3
"""
Script to Create a Python script that prints hello with any arguments passed to it
"""


def main(args=None):
    """Main entry point for the script."""
    if args is None:
        args = []

    print(f"Hello from {__file__}!")
    print(f"Arguments: {args}")


if __name__ == "__main__":
    import sys

    main(sys.argv[1:])
