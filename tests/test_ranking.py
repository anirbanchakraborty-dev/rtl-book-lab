"""The choice of the few seeds that reach everything."""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent / "tb/regressions"))

from ranking import Report, rank  # noqa: E402


def test_the_seed_that_adds_most_comes_first():
    assert rank([Report(1, 9, {"a"}), Report(2, 9, {"a", "b"}), Report(3, 9, {"c"})]) == [2, 3]


def test_of_two_equal_seeds_the_shorter_one_is_chosen():
    assert rank([Report(1, 9, {"a"}), Report(2, 5, {"a"})]) == [2]


def test_a_seed_that_adds_nothing_is_left_out():
    assert rank([Report(1, 9, {"a", "b"}), Report(2, 1, {"b"})]) == [1]


def test_nothing_to_reach_needs_no_seed():
    assert rank([]) == []
