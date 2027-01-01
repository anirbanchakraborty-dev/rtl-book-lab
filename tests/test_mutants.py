"""What tools/mutants.py reads from Yosys, and how it counts."""

import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))

import mutants  # noqa: E402

ADDER = r"-mode const1 -module fifo -cell $/a/b/fifo.sv:40$add$9 -port \Y -portbit 3 -ctrlbit 1"
CHOICE = r"-mode cnot0 -module fifo -cell $procmux$36 -port \A -portbit 1 -ctrlbit 2"


def test_a_cell_names_its_own_line():
    assert mutants.source_line(ADDER, "/a/b/fifo.sv:13.32-13.37 /a/b/fifo.sv:40.2-40.9") == "/a/b/fifo.sv:40"


def test_a_choice_takes_the_first_place():
    assert mutants.source_line(CHOICE, "/a/b/fifo.sv:41.11-41.15 /a/b/fifo.sv:41.7-41.41") == "/a/b/fifo.sv:41"


def test_the_name_says_what_is_wrong():
    assert mutants.Mutant(1, ADDER, "").name == "output bit 3 of the addition stuck at 1"
    assert mutants.Mutant(1, CHOICE, "").name == "input A bit 1 of the choice inverted while bit 2 is 0"


def test_a_mutant_without_effect_is_no_miss():
    found = mutants.Mutant(1, ADDER, "fifo.sv:40", ["a_test"])
    missed = mutants.Mutant(2, ADDER, "fifo.sv:40")
    harmless = mutants.Mutant(3, CHOICE, "fifo.sv:41", differs=False)
    lines = mutants.report([found, missed, harmless])
    assert lines[0] == "3 mutants: 1 found, 1 missed, 1 without effect"
    assert [line.split()[0] for line in lines[1:]] == ["fifo.sv:40", "2"]


def test_the_switch_replaces_the_port():
    verilog = "module fifo(clk, mutant);\n  input [15:0] mutant;\n  wire [15:0] mutant;\nendmodule\n"
    changed = mutants.with_switch(verilog)
    assert changed.startswith("module fifo(clk);\n  reg [15:0] mutant;\n  initial if")
    assert "input" not in changed


def test_an_unknown_form_is_refused():
    with pytest.raises(RuntimeError, match="form this program doesn't know"):
        mutants.with_switch("module fifo(clk);\nendmodule\n")
