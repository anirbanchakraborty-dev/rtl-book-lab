import json
import os
import subprocess
import sys

import pytest
from test_run import FIX, ROOT, fails_with, run

sys.path.insert(0, str(ROOT / "tools"))
import lab  # noqa: E402


def test_a_testbench_in_systemverilog_passes_and_catches_its_bug():
    r = run("bench")
    assert r.returncode == 0, r.stdout + r.stderr
    assert "bench  increment_tb: pass: 16 values checked" in r.stdout
    assert "bench  increment_tb increment_bug.sv: caught" in r.stdout
    record = json.loads((FIX / "bench" / "passed.json").read_text())
    assert {
        "tests/fixtures/bench/increment.sv",
        "tests/fixtures/bench/increment_bug.sv",
        "tests/fixtures/bench/increment_tb.sv",
    } <= set(record["files"])
    assert list(record["tools"]) == ["verilator"]


def test_a_testbench_that_never_says_pass_fails():
    fails_with("bench_silent", "the program ended without a line that begins with pass")


def test_a_testbench_that_misses_its_bug_fails():
    fails_with("bench_blind", "bug not caught")


def test_a_bug_that_ends_a_testbench_without_an_error_is_not_caught():
    fails_with("bench_stuck", "the program broke on the bug without an error of its own")


def test_a_testbench_needs_its_files():
    with pytest.raises(ValueError, match="names no file"):
        lab.Testbench("demo_tb", tb=[])


def test_a_bug_in_a_testbench_needs_its_files():
    with pytest.raises(ValueError, match="a bug needs its files"):
        lab.Testbench("demo_tb", tb=["demo_tb.sv"], bugs=[{"says": "x"}])


def test_a_lab_with_no_design_and_no_testbench_is_refused(tmp_path):
    (tmp_path / "lab.toml").write_text("")
    with pytest.raises(ValueError, match="holds no"):
        lab.load(tmp_path)


def test_a_testbench_records_its_waves_when_asked():
    waves = ROOT / "build" / "bench" / "increment_tb" / "bench" / "increment_tb.vcd"
    run("bench")
    assert not waves.exists()
    command = [sys.executable, str(ROOT / "tools" / "run.py"), str(FIX / "bench"), "--stage", "bench"]
    r = subprocess.run(command, cwd=ROOT, env={**os.environ, "WAVES": "1"}, capture_output=True, text=True)
    assert r.returncode == 0, r.stdout + r.stderr
    assert waves.is_file()


def test_a_testbench_leaves_its_coverage_when_asked():
    assert run("bench_cover").returncode == 0
    counts = (ROOT / "build" / "bench_cover" / "cover_tb" / "bench" / "coverage.dat").read_text()
    assert "left" in counts and "right" in counts
    run("bench")
    assert not (ROOT / "build" / "bench" / "increment_tb" / "bench" / "coverage.dat").exists()


def test_a_testbench_counts_the_points_of_its_design_when_asked():
    assert run("bench_points").returncode == 0
    header = (ROOT / "build" / "bench_points" / "increment_tb" / "bench" / "work" / "Vincrement_tb___024root.h").read_text()
    assert "__Vcoverage" in header


# Each of these builds UVM, which takes about half a minute on a laptop and several on GitHub's machines.
slow = pytest.mark.skipif("CI" in os.environ, reason="UVM is built on the author's Mac, not on GitHub")


@slow
def test_every_uvm_test_runs_and_its_bug_is_caught():
    r = run("bench_uvm")
    assert r.returncode == 0, r.stdout + r.stderr
    assert "bench  increment_uvm_tb: pass: low_test, high_test" in r.stdout
    assert "bench  increment_uvm_tb increment_bug.sv: caught by low_test" in r.stdout
    record = json.loads((FIX / "bench_uvm" / "passed.json").read_text())
    assert set(record["tools"]) == {"uvm", "verilator"}


@slow
def test_a_uvm_testbench_is_judged_by_its_error_counts():
    # Verilator's program ends with exit code 0 even when UVM has counted a fatal error.
    r = run("bench_uvm_wrong")
    assert r.returncode == 1
    assert "FAIL  bench  increment_uvm_tb" in r.stdout
    assert "nobody_test: 0 errors, 1 fatal" in r.stdout
    assert "pass  bench  blind_uvm_tb: pass: blind_test" in r.stdout
    assert "FAIL  bench  blind_uvm_tb increment_bug.sv" in r.stdout
    assert "bug not caught" in r.stdout


def test_fast_leaves_out_uvm():
    r = subprocess.run(
        [sys.executable, str(ROOT / "tools" / "run.py"), str(FIX / "bench_uvm"), "--fast"],
        cwd=ROOT,
        capture_output=True,
        text=True,
    )
    assert r.returncode == 0, r.stdout + r.stderr
    assert "increment_uvm_tb" not in r.stdout
