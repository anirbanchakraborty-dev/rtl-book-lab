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


def test_a_step_that_must_stay_open():
    assert run.verdict("[options]\nmode prove\ndepth 8\nexpect unknown\n") == "neither proved nor refuted, as expected"


def test_a_cover_run_reaches_its_cases():
    assert run.verdict("[options]\nmode cover\ndepth 4\n") == "every cover reached"


def test_a_cover_that_must_stay_unreached():
    assert run.verdict("[options]\nmode cover\ndepth 40\nexpect fail\n") == "a cover was not reached, as expected"


def test_assumptions_that_contradict_each_other():
    assert run.verdict("[options]\nmode bmc\ndepth 40\nexpect error\n") == "no input satisfies the assumptions, as expected"


def test_an_expected_error_must_come_from_the_assumptions():
    sby = "[options]\nmode bmc\nexpect error\n"
    assert run.right_reason(sby, "engine_0: Assumptions are unsatisfiable!")
    assert not run.right_reason(sby, "ERROR: syntax error, unexpected TOK_ID")
    assert run.right_reason("[options]\nmode bmc\n", "DONE (PASS, rc=0)")
