"""The seeds of a sweep."""

import os


# listing:seeds
def seeds(count):
    """The seeds 0 to count - 1, or only the seed that the variable SEED names."""
    if "SEED" in os.environ:
        return [int(os.environ["SEED"])]
    return range(count)
# end:seeds
