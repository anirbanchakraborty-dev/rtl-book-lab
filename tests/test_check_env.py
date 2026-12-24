"""check-env.sh against a PATH that holds only stub programs."""

import os
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCRIPT = ROOT / "tools" / "check-env.sh"


def tool_rows():
    for line in (ROOT / "tools" / "tools.txt").read_text().splitlines():
        if line and not line.startswith("#"):
            yield line.split("\t")


def stub(folder, name, output):
    path = folder / name
    path.write_text(f"#!/bin/sh\necho '{output}'\n")
    path.chmod(0o755)


def good_stubs(folder):
    for name, minimum, _parts, _version, _install in tool_rows():
        stub(folder, name, "present" if minimum == "-" else f"{name} {minimum}")


def run(folder, *args):
    return subprocess.run(
        ["/bin/bash", str(SCRIPT), *args],
        env={"PATH": str(folder), "HOME": os.environ["HOME"]},
        capture_output=True,
        text=True,
    )


def test_missing_and_old_tools_are_reported_together(tmp_path):
    good_stubs(tmp_path)
    (tmp_path / "nvc").unlink()
    stub(tmp_path, "verilator", "Verilator 5.010 2023-04-30")
    r = run(tmp_path)
    assert r.returncode == 1
    assert "nvc" in r.stdout and "brew install nvc" in r.stdout
    assert "verilator" in r.stdout and "5.054" in r.stdout


def test_good_versions_pass(tmp_path):
    good_stubs(tmp_path)
    r = run(tmp_path)
    assert r.returncode == 0, r.stdout + r.stderr


def test_part_checks_only_its_own_tools(tmp_path):
    good_stubs(tmp_path)
    (tmp_path / "mcy").unlink()
    assert run(tmp_path, "--part", "I").returncode == 0
    r = run(tmp_path, "--part", "XI")
    assert r.returncode == 1 and "mcy" in r.stdout


def test_unknown_part_is_a_usage_error(tmp_path):
    good_stubs(tmp_path)
    assert run(tmp_path, "--part", "XII").returncode == 2


def test_an_old_homebrew_tool_is_told_to_refresh_the_list_first(tmp_path):
    good_stubs(tmp_path)
    stub(tmp_path, "verilator", "Verilator 5.010 2023-04-30")
    r = run(tmp_path)
    assert "install: brew update && brew install verilator" in r.stdout
