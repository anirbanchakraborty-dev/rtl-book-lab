"""tools/run.py on small labs: one good, the rest built to fail."""

import functools
import json
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FIX = ROOT / "tests" / "fixtures"


@functools.cache
def run(name):
    return subprocess.run(
        [sys.executable, str(ROOT / "tools" / "run.py"), str(FIX / name)],
        cwd=ROOT,
        capture_output=True,
        text=True,
    )


def fails_with(name, message):
    r = run(name)
    assert message in r.stdout, r.stdout + r.stderr
    assert r.returncode == 1


def test_good_design_passes():
    r = run("good")
    assert r.returncode == 0, r.stdout + r.stderr
    record = json.loads((FIX / "good" / "passed.json").read_text())
    assert "tests/fixtures/good/counter.vhd" in record["files"]
    assert {"verilator", "nvc", "ghdl", "yosys"} <= set(record["tools"])


def test_bug_the_test_misses_fails():
    fails_with("blind", "bug not caught")


def test_bug_that_does_not_compile():
    fails_with("broken", "bug did not run")


def test_bug_that_only_warns_still_runs():
    r = run("warns")
    assert "choose_bug.sv: caught" in r.stdout, r.stdout + r.stderr


def test_bug_that_a_check_in_the_design_stops():
    r = run("warns")
    assert "choose_unique.sv: caught by a check in the design" in r.stdout, r.stdout + r.stderr
    assert r.returncode == 0


def test_zero_tests_is_a_failure():
    fails_with("empty", "no tests ran")


def test_failure_leaves_no_record():
    record = FIX / "blind" / "passed.json"
    record.write_text("{}")
    run.cache_clear()
    assert run("blind").returncode == 1
    assert not record.exists()


def test_a_file_edited_during_the_run_is_not_recorded():
    lab = ROOT / "build" / "edited-lab"
    shutil.rmtree(lab, ignore_errors=True)
    lab.mkdir(parents=True)
    for name in ("counter.sv", "counter.vhd", "test_counter.py"):
        shutil.copy(FIX / "good" / name, lab)
    (lab / "lab.toml").write_text(
        """[[design]]
top = "counter"
sv = ["build/edited-lab/counter.sv"]
vhdl = ["build/edited-lab/counter.vhd"]
test = "build/edited-lab/test_counter.py"
simulators = ["icarus"]
"""
    )
    edit = f"with open({str(lab / 'counter.sv')!r}, 'a') as design:\n    design.write('// edited\\n')\n"
    with open(lab / "test_counter.py", "a") as test:
        test.write("\n" + edit)
    r = run(lab)
    assert "changed during the run: build/edited-lab/counter.sv" in r.stdout, r.stdout + r.stderr
    assert r.returncode == 1
    assert not (lab / "passed.json").exists()


def test_languages_that_differ_are_not_equivalent():
    fails_with("differ", "unproven $equiv")


def test_languages_that_use_different_clock_edges_are_not_equivalent():
    fails_with("edge", "unproven $equiv")


def test_a_register_inside_the_design_is_compared():
    r = run("chain")
    assert r.returncode == 0, r.stdout + r.stderr


def test_a_register_inside_the_design_on_another_edge_is_caught():
    fails_with("chain_edge", "unproven $equiv")


def test_verilator_starts_registers_at_a_random_value():
    r = run("unset")
    assert r.returncode == 0, r.stdout + r.stderr


def test_a_latch_nobody_asked_for_is_a_failure():
    fails_with("latch", "FAIL  synth  line sv")
    fails_with("latch", "FAIL  synth  line_star sv")


def test_only_gates_are_counted_when_modules_hold_modules():
    r = run("nested")
    assert "synth  all3 sv: 2 cells" in r.stdout, r.stdout + r.stderr
    assert r.returncode == 0


def test_a_waived_warning_does_not_stop_the_simulation():
    r = run("waived")
    assert "pass  sim    keeper verilator" in r.stdout, r.stdout + r.stderr
    assert r.returncode == 0


def test_a_design_that_meets_its_clock_passes():
    r = run("timed")
    assert "pass  timing counter sv: " in r.stdout, r.stdout + r.stderr
    assert "pass  timing counter vhdl: " in r.stdout
    assert r.returncode == 0


def test_a_design_that_misses_its_clock_fails():
    fails_with("slow", "FAIL  timing counter sv")
    fails_with("slow", "FAIL  timing counter vhdl")
    fails_with("slow", " MHz, goal 2000 MHz")
