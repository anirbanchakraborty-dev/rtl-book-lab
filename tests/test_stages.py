"""Which checks a design gets, without running any of them."""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))

import run  # noqa: E402
import pytest  # noqa: E402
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


def test_a_bug_can_name_the_simulators_that_show_it():
    bugs = [
        {"language": "sv", "files": ["bug.sv"], "simulators": ["icarus"]},
        {"language": "sv", "files": ["other.sv"]},
    ]
    design = Design("demo", sv=["a.sv"], bugs=bugs)
    assert labels(run.bug, design) == ["demo icarus bug.sv", "demo verilator other.sv", "demo icarus other.sv"]


def test_a_bug_that_names_a_simulator_of_the_other_language_is_refused():
    bugs = [{"language": "sv", "files": ["bug.sv"], "simulators": ["nvc"]}]
    with pytest.raises(ValueError, match="demo: nvc does not run the sv bug"):
        Design("demo", sv=["a.sv"], bugs=bugs)
