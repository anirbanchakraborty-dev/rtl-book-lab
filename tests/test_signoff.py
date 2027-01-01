"""The report says yes only for results that were made from the delivered files."""

import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))
import signoff

PLAN = """title = "door"
[[question]]
text = "Do the tests pass?"
needs = ["^sim .* icarus", "^sim .* nvc"]
"""


def project(root, results, seen="module door; endmodule"):
    """A lab with one design, whose last run saw `seen` and printed `results`."""
    for name in ("labs/door", "build/door", "hdl"):
        (root / name).mkdir(parents=True)
    (root / "hdl/door.sv").write_text(seen)
    (root / "hdl/door.vhd").write_text("entity door is end;")
    files = {name: signoff.digest(root / name) for name in ("hdl/door.sv", "hdl/door.vhd")}
    (root / "hdl/door.sv").write_text("module door; endmodule")
    (root / "labs/door/signoff.toml").write_text(PLAN)
    (root / "labs/door/lab.toml").write_text('[[design]]\ntop = "door"\nsv = ["hdl/door.sv"]\nvhdl = ["hdl/door.vhd"]\n')
    (root / "labs/door/passed.json").write_text(json.dumps({"files": files}))
    (root / "build/door/results.json").write_text(json.dumps({"files": files, "results": results}))
    return root


BOTH = ["sim    door icarus: 1 of 1 tests", "sim    door nvc: 1 of 1 tests"]


def test_a_design_with_every_answer_may_be_signed_off(tmp_path):
    lines, signed = signoff.report("door", project(tmp_path, BOTH))
    assert signed
    assert "yes   Do the tests pass?" in lines
    assert lines[-1] == "may be signed off"


def test_a_missing_result_leaves_the_question_open(tmp_path):
    lines, signed = signoff.report("door", project(tmp_path, BOTH[:1]))
    assert not signed
    assert "OPEN  Do the tests pass?" in lines
    assert "        no result for ^sim .* nvc" in lines


def test_results_of_another_version_do_not_count(tmp_path):
    lines, signed = signoff.report("door", project(tmp_path, BOTH, seen="module door; initial $finish; endmodule"))
    assert not signed
    assert "        door was run on another version of hdl/door.sv" in lines


def test_a_lab_that_failed_last_time_has_no_results(tmp_path):
    root = project(tmp_path, BOTH)
    (root / "labs/door/passed.json").unlink()
    lines, signed = signoff.report("door", root)
    assert not signed
    assert "        door has no full run without a failure" in lines


def test_results_and_record_have_to_be_from_one_run(tmp_path):
    root = project(tmp_path, BOTH)
    (root / "build/door/results.json").write_text(json.dumps({"files": {}, "results": BOTH}))
    lines, signed = signoff.report("door", root)
    assert not signed
