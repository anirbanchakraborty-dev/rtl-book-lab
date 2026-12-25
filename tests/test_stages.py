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


def test_a_bug_is_named_by_its_faulty_file():
    design = Design("demo", sv=["hdl/part.sv", "hdl/demo.sv"], vhdl=["hdl/part.vhd", "hdl/demo.vhd"])
    faulty = {"language": "vhdl", "files": ["hdl/part.vhd", "hdl/bugs/lost_word.vhd"]}
    assert design.bug_name(faulty) == "lost_word.vhd"
    assert design.bug_name({"language": "sv", "files": ["hdl/bugs/demo.sv"]}) == "demo.sv"
    assert design.bug_name({"language": "sv", "files": ["hdl/part.sv"]}) == "part.sv"


def test_only_a_design_with_a_coverage_goal_is_measured():
    assert labels(run.coverage, Design("demo", sv=["a.sv"], test="t.py")) == []
    design = Design("demo", sv=["a.sv"], test="t.py", coverage={"verilator": {"line": 100}})
    assert labels(run.coverage, design) == ["demo verilator"]


def test_coverage_in_a_simulator_that_has_none_is_refused():
    with pytest.raises(ValueError, match="demo: icarus measures no coverage"):
        Design("demo", sv=["a.sv"], test="t.py", coverage={"icarus": {"line": 100}})
