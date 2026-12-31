"""UVM's summary is read whatever the size of its counts."""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))

import uvm


def test_no_errors_pass():
    assert uvm.verdict("UVM_ERROR :    0\nUVM_FATAL :    0\n") == (True, "0 errors, 0 fatal")


def test_a_count_of_five_digits_leaves_no_space():
    assert uvm.verdict("UVM_ERROR :18764\nUVM_FATAL :    1\n") == (False, "18764 errors, 1 fatal")


def test_a_run_without_a_summary_fails():
    assert uvm.verdict("%Error: stopped\n")[0] is False
