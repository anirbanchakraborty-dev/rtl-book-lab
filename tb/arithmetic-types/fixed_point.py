"""The rounding and the limits that the designs of this lab must keep to."""

from fractions import Fraction
from math import floor

ONE = 1 << 14  # the pattern of 1.0 with 14 fraction bits


# listing:model
def rounded(total):
    """Take a number with 14 fraction bits to the nearest one with 7."""
    exact = Fraction(total, 2**14)
    steps = floor(exact * 2**7 + Fraction(1, 2))
    return max(-128, min(127, steps))
# end:model
