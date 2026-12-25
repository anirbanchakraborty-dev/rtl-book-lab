"""What the runner says about a proof that ended as its file expects."""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parents[1] / "tools"))

import run


def test_a_bounded_run_is_no_proof():
    assert run.verdict("[options]\nmode bmc\ndepth 40\n") == "no failure in 40 steps"


def test_the_default_depth_is_twenty():
    assert run.verdict("[options]\nmode bmc\n") == "no failure in 20 steps"


def test_one_step_is_enough_without_registers():
    assert run.verdict("[options]\nmode bmc\ndepth 1\n") == "proved"


def test_a_complete_proof():
    assert run.verdict("[options]\nmode prove\ndepth 12\n") == "proved"


def test_an_expected_failure():
    assert run.verdict("[options]\nmode bmc\ndepth 40\nexpect fail\n") == "a counterexample, as expected"


def test_a_cover_run_reaches_its_cases():
    assert run.verdict("[options]\nmode cover\ndepth 4\n") == "every cover reached"
