import json
import sys

from test_run import FIX, ROOT, fails_with, run

sys.path.insert(0, str(ROOT / "tools"))
from run import VHDL_FAILURE  # noqa: E402


def test_a_testbench_in_vhdl_passes_and_catches_its_bug_in_both_simulators():
    r = run("vhdl_bench")
    assert r.returncode == 0, r.stdout + r.stderr
    for simulator in ("nvc", "ghdl"):
        assert f"bench  plus_one_tb {simulator}: pass" in r.stdout
        assert f"bench  plus_one_tb {simulator} plus_one_bug.vhd: caught" in r.stdout
    record = json.loads((FIX / "vhdl_bench" / "passed.json").read_text())
    assert "tests/fixtures/vhdl_bench/plus_one_tb.vhd" in record["files"]
    assert list(record["tools"]) == ["ghdl", "nvc"]


def test_a_vhdl_testbench_that_never_says_pass_fails():
    fails_with("vhdl_bench_silent", "the program ended without reporting pass")


def test_a_vhdl_testbench_that_misses_its_bug_fails():
    fails_with("vhdl_bench_missed", "bug not caught")


def test_a_testbench_with_osvvm_passes_and_catches_its_bug():
    r = run("vhdl_bench_osvvm")
    assert r.returncode == 0, r.stdout
    assert "plus_one_osvvm nvc plus_one_bug.vhd: caught" in r.stdout
    assert "plus_one_osvvm ghdl plus_one_bug.vhd: caught" in r.stdout
    record = json.loads((FIX / "vhdl_bench_osvvm" / "passed.json").read_text())
    assert "osvvm" in record["tools"]


def test_an_osvvm_testbench_without_a_check_fails():
    fails_with("vhdl_bench_no_checks", "the program ended without reporting pass")


def test_a_testbench_with_uvvm_passes_and_catches_its_bug():
    r = run("vhdl_bench_uvvm")
    assert r.returncode == 0, r.stdout
    assert "plus_one_uvvm nvc plus_one_bug.vhd: caught" in r.stdout
    assert "plus_one_uvvm ghdl plus_one_bug.vhd: caught" in r.stdout
    record = json.loads((FIX / "vhdl_bench_uvvm" / "passed.json").read_text())
    assert "uvvm" in record["tools"]


def test_a_simulator_out_of_memory_has_not_caught_a_bug():
    assert not VHDL_FAILURE.search("** Fatal: 852500ps+163: out of memory attempting to allocate 1377032 byte object")
    assert VHDL_FAILURE.search("** Error: 10ns+0: wrong sum")
