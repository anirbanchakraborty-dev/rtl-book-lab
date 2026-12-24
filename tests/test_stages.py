"""Which checks a design gets, without running any of them."""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))

import run  # noqa: E402
from lab import Design  # noqa: E402


def labels(stage, design):
    return [label for label, _ in stage(None, design)]


def test_simulation_only_design_skips_verilator_and_synthesis():
    design = Design(
        "demo", sv=["a.sv"], vhdl=["a.vhd"], simulators=["icarus", "nvc", "ghdl"], synthesis=False
    )
    assert labels(run.lint, design) == ["demo nvc", "demo ghdl"]
    assert labels(run.synth, design) == []


def test_a_file_the_test_reads_belongs_to_the_design():
    assert "tb/demo/expected.txt" in Design("demo", data=["tb/demo/expected.txt"]).files()
