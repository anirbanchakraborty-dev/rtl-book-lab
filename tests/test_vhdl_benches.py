import json

from test_run import FIX, fails_with, run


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
