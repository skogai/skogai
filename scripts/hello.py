#!/usr/bin/env python3
"""
@describe classic hello world with the first arg being name with default World and and prints Hello $1
@arg name=World
"""


def main(args=None):
    import os

    """Main entry point for the script."""
    # set first argument to os.environ.get("name", "World")
    if args and args[0] != "":
        print(f"Hello {args[0]}!")
    else:
        agent = os.environ.get("SKOGAI_AGENT_NAME")
        print(f"Hello {agent}!")


if __name__ == "__main__":
    import sys

    main(sys.argv[1:])
