"""Run the shared cocotb test on one generated file and say what it reported.

usage: check.py <verilog file> <build folder>
"""

import json
import subprocess
import sys
from pathlib import Path

LAB = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(LAB / "tools"))
from lab import read_results  # noqa: E402

source, build = sys.argv[1], Path(sys.argv[2]).resolve()
simulator = "icarus"
build.mkdir(parents=True, exist_ok=True)
(build / "results.xml").unlink(missing_ok=True)
job = {
    "build": str(build),
    "test": str(Path(__file__).resolve().parent / "test_scenario.py"),
    "simulator": simulator,
    "files": [str(Path(source).resolve())],
    "top": "counter",
}
with open(build / "sim.log", "w") as log:
    subprocess.run(
        [sys.executable, "-B", str(LAB / "tools" / "lab.py"), json.dumps(job)],
        stdout=log,
        stderr=subprocess.STDOUT,
    )
r = read_results(build / "results.xml")
if r.ran == 1 and r.passed == 1:
    print("PASSED")
elif r.ran == 1 and r.assertion_failures == 1:
    print("CAUGHT AssertionError")
else:
    print(f"BROKEN ran={r.ran} see {build / 'sim.log'}")
