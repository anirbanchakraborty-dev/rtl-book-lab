"""The rules that ghdl synth leaves in its Verilog, turned into assertions for Yosys."""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parents[1] / "tools"))

import psl_rules

VERILOG = """  always @*
    if (!n83)
      $fatal(1, "assertion failure offer_stands");
  always @*
    if (!n91)
      $fatal(1, "assertion(cover) failure offer_stands_cover");
"""


def test_a_rule_becomes_an_assertion():
    assert "      offer_stands : assert (0);\n" in psl_rules.for_yosys(VERILOG)


def test_the_cover_lines_check_nothing():
    text = psl_rules.for_yosys(VERILOG)
    assert "cover" not in text
    assert "$fatal" not in text


def test_other_lines_stay():
    assert psl_rules.for_yosys("  assign a = b;\n") == "  assign a = b;\n"


def test_an_unknown_fatal_line_is_refused():
    try:
        psl_rules.for_yosys('  $fatal(1, "something else");\n')
    except ValueError:
        return
    raise AssertionError("the line was accepted")


def test_an_assumption_becomes_an_assumption():
    line = "  holds: assert n23 = '1' severity warning; --  assume\n"
    assert psl_rules.assumes_and_covers(line) == "  always @* holds : assume (n23);\n"


def test_a_cover_becomes_a_cover():
    line = "  seen: assert n67 = '1' severity note; --  cover\n"
    assert psl_rules.assumes_and_covers(line) == "  always @* seen : cover (n67);\n"


def test_an_unknown_form_of_assumption_is_refused():
    try:
        psl_rules.assumes_and_covers("  holds: assert n23 = '1' severity error;\n")
    except ValueError:
        return
    raise AssertionError("the line was accepted")
