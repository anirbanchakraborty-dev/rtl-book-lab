import json
import re
from pathlib import Path

from test_run import FIX, run

LAB = Path(__file__).resolve().parent.parent


def test_a_testbench_calls_a_model_in_c_from_both_languages():
    r = run("c_model")
    assert r.returncode == 0, r.stdout + r.stderr
    assert "bench  plus_one_c_tb: pass" in r.stdout
    assert "bench  plus_one_c_tb plus_one_bug.sv: caught" in r.stdout
    for simulator in ("nvc", "ghdl"):
        assert f"bench  plus_one_c_bench {simulator}: pass" in r.stdout
        assert f"bench  plus_one_c_bench {simulator} plus_one_bug.vhd: caught" in r.stdout
    record = json.loads((FIX / "c_model" / "passed.json").read_text())
    assert "tests/fixtures/c_model/model.cpp" in record["files"]


def test_the_header_of_verilator_is_compared_with_the_functions():
    """Without the block, a function with a wrong type is another function to C++, and nothing is said."""
    for file in (LAB / "tb").rglob("*.cpp"):
        text = file.read_text()
        if re.search(r'#include "V\w+__Dpi\.h"', text):
            assert 'extern "C" {' in text, file
