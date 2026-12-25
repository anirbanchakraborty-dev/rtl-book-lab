"""Runs psl_forms in NVC and GHDL and compares the reported failures with meanings.py."""

import random
import re
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import NamedTuple

sys.path.insert(0, str(Path(__file__).resolve().parent))

from meanings import MEANINGS, failing_clocks  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent.parent
SOURCES = [ROOT / "hdl/vhdl/psl-for-vhdl/psl_forms.vhd", ROOT / "tb/psl-for-vhdl/forms_bench.vhd"]
CLOCKS = 2000
# NVC writes "** Error: 145ns+1: twice", GHDL "psl_forms.vhd:20:3:@145ns:(psl assertion error): twice".
REPORT = re.compile(r"(?:Error: |@)(\d+)ns(?:\+\d+: |:\(psl assertion error\): )(\w+)")


class Count(NamedTuple):
    due: int  # clocks at which the rule fails
    missed: int  # of these, the ones without a report
    false: int  # clocks with a report at which it doesn't fail


def commands(simulator, bits):
    generics = [f"-g{name}_BITS={text}" for name, text in bits.items()]
    if simulator == "nvc":
        build = ["nvc", "--std=2008", "-a", *map(str, SOURCES), "-e", *generics, "forms_bench"]
        return [build, ["nvc", "--std=2008", "-r", "--exit-severity=failure", "forms_bench"]]
    return [
        ["ghdl", "-a", "--std=08", *map(str, SOURCES)],
        ["ghdl", "-e", "--std=08", "forms_bench"],
        ["ghdl", "-r", "--std=08", "forms_bench", *generics],
    ]


def compare(simulator, folder):
    """A Count for each rule, from one run with random values."""
    rng = random.Random(2026)
    share = {"A": 0.5, "B": 0.4, "RST": 0.05}
    values = {name: [rng.random() < part for _ in range(CLOCKS)] for name, part in share.items()}
    bits = {name: "".join("01"[value] for value in stream) for name, stream in values.items()}
    for command in commands(simulator, bits):
        done = subprocess.run(command, cwd=folder, capture_output=True, text=True)
        output = done.stdout + done.stderr
        if done.returncode:
            raise RuntimeError(f"{' '.join(command)[:200]}\n{output[:2000]}")
    reported = {name: set() for name in MEANINGS}
    for time, name in REPORT.findall(output):
        reported[name].add((int(time) - 5) // 10)
    counts = {}
    for name in MEANINGS:
        due = failing_clocks(name, *values.values())
        # An attempt near the end of the record may still be open there.
        found = {k for k in reported[name] if k < CLOCKS - 20}
        due = {k for k in due if k < CLOCKS - 20}
        counts[name] = Count(len(due), len(due - found), len(found - due))
    return counts


if __name__ == "__main__":
    for simulator in ("nvc", "ghdl"):
        with tempfile.TemporaryDirectory() as folder:
            print(f"{simulator:<20} {'due':>5} {'missed':>7} {'false':>6}")
            for name, count in compare(simulator, folder).items():
                print(f"{name:<20} {count.due:>5} {count.missed:>7} {count.false:>6}")
