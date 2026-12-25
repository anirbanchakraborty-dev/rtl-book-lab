"""Which seeds run when."""

import os

from seeds import seeds

# listing:lists
# The seeds that the ranking chose from the full run.
QUICK = [4, 13]


def block(count):
    """The seeds 0 to count - 1, or count seeds from the number in the variable FIRST on."""
    first = int(os.environ.get("FIRST", 0))
    return range(first, first + count) if first else seeds(count)
# end:lists
