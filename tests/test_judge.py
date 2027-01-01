"""What tools/judge.py takes from a text that a program has written, and what it refuses."""

import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))

import judge  # noqa: E402


@pytest.mark.parametrize(
    "rule",
    [
        "count <= 4'd8",
        "out_valid == (count != 0)",
        "!$past(out_valid && !out_ready) || $stable(out_data)",
        "$countones({in_ready, out_valid}) >= 1",
    ],
)
def test_ports_and_known_functions_are_read(rule):
    assert judge.unknown_word(rule, judge.PORTS) is None


@pytest.mark.parametrize(
    ("rule", "word"),
    [
        ("dut.wr_ptr == 0", "dut"),
        ("$system(1)", "$system"),
        ("count == `SECRET", "`SECRET"),
        ("count == 0; initial $finish", ";"),
        ("count == 0 // always", "//"),
        ('count == "a"', '"a"'),
    ],
)
def test_everything_else_is_refused(rule, word):
    assert judge.unknown_word(rule, judge.PORTS) == word


def test_a_width_in_front_of_a_bracket_is_known():
    assert judge.unknown_word("count == 4'($past(count) + $past(in_valid))", judge.PORTS) is None
    assert judge.unknown_word("count == 4'(wr_ptr)", judge.PORTS) == "wr_ptr"
    assert judge.unknown_word("count == 4'{1, 2}", judge.PORTS) is not None


def test_only_named_rules_are_taken():
    answer = "Here are the rules\nnever_nine: count <= 8\n\n- a remark\nempty: count != 0 || !out_valid\n"
    assert judge.proposals(answer) == {"never_nine": "count <= 8", "empty": "count != 0 || !out_valid"}
