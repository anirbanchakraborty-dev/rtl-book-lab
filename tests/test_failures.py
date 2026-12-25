"""The grouping of failed tests by what their messages say."""

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).parent.parent
SCRIPT = ROOT / "tb/regressions/failures.py"
CASE = '<testcase classname="t" name="{}">{}</testcase>'
FAILED = '<failure message="{}" type="AssertionError">Traceback</failure>'


def results(folder, *cases):
    folder.mkdir(parents=True)
    body = "".join(CASE.format(name, FAILED.format(says) if says else "") for name, says in cases)
    (folder / "results.xml").write_text(f"<testsuites><testsuite>{body}</testsuite></testsuites>")


def show(folder):
    done = subprocess.run([sys.executable, SCRIPT, folder], capture_output=True, text=True, check=True)
    return done.stdout.splitlines()


def test_messages_that_differ_only_in_numbers_are_one_group(tmp_path):
    results(tmp_path / "run", ("w/seed=1", "word 0c of input 0 at 45 ns is late"), ("w/seed=2", "word ff of input 3 at 7825 ns is late"))
    assert show(tmp_path)[0] == "2 failures: word # of input # at # ns is late"


def test_the_largest_group_comes_first(tmp_path):
    results(tmp_path / "run", ("a", "lost"), ("b", "late 1"), ("c", "late 2"))
    lines = [line for line in show(tmp_path) if not line.startswith(" ")]
    assert lines == ["2 failures: late #", "1 failure: lost"]


def test_a_group_names_its_first_test_and_that_message(tmp_path):
    results(tmp_path / "run", ("a", ""), ("w/seed=4", "late 7&#10;assert 0 == 3"), ("w/seed=9", "late 8"))
    assert show(tmp_path)[1:3] == ["  first: w/seed=4", "  late 7"]


def test_all_runs_below_the_folder_are_read(tmp_path):
    results(tmp_path / "one", ("a", "late 1"))
    results(tmp_path / "two/deep", ("a", "late 2"))
    assert show(tmp_path)[0] == "2 failures: late #"


def test_a_clean_run_says_so(tmp_path):
    results(tmp_path / "run", ("a", ""))
    assert show(tmp_path) == ["no failures in 1 test"]


def test_a_folder_without_results_is_an_error(tmp_path):
    done = subprocess.run([sys.executable, SCRIPT, tmp_path], capture_output=True, text=True)
    assert done.returncode == 1
    assert "no results.xml" in done.stderr
