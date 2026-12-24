"""tools/run.py on small labs: one good, the rest built to fail."""

import functools
import json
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


def test_languages_that_differ_are_not_equivalent():
    fails_with("differ", "unproven $equiv")


def test_languages_that_use_different_clock_edges_are_not_equivalent():
    fails_with("edge", "unproven $equiv")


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
