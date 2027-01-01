"""Compare the four testbenches of the chapter Choosing a VHDL Method on one FIFO.

usage: uv run tools/compare_methods.py [--seeds 20]

Counts the lines of code, and measures how long NVC needs to compile a testbench and to run it
with 40 and with 1,000 packets. With --seeds it also runs every planted fault with that many seeds.
Run the lab once before, because the two VHDL libraries are taken from the build folder.
"""
import argparse
import os
import re
import statistics
import subprocess
import sys
import tempfile
import time
from pathlib import Path

from vhdl_library import options

ROOT = Path(__file__).resolve().parent.parent
BENCHES = ROOT / "tb/vhdl-methods-compared"
FIFO = ROOT / "hdl/vhdl/synchronous-fifo"
GOOD = FIFO / "fifo.vhd"
FAULTS = [
    ROOT / "hdl/bugs/pyuvm/full_ignored.vhd",
    ROOT / "hdl/bugs/pyuvm/stays_full.vhd",
    ROOT / "hdl/bugs/pyuvm/long_streak.vhd",
    ROOT / "hdl/bugs/vhdl-testbenches/overwritten.vhd",
]
METHODS = {"plain": None, "with_osvvm": "osvvm", "with_uvvm": "uvvm", "cocotb": None}
FAILED = re.compile(r"Failure:|DONE +FAILED|DONE +STOPLIMIT|DONE +TIMEOUT|\*\*\* +(ERROR|FAILURE) #|FAIL=[1-9]")
PASSED = re.compile(r"Note: .*pass:|DONE +PASSED|Simulation SUCCESS|PASS=1 FAIL=0")


def code_lines(path):
    """Lines that are neither empty nor only a comment. A docstring of one line counts as a comment."""
    comment = ("--", "#", '"""')
    return sum(1 for line in path.read_text().splitlines() if line.strip() and not line.strip().startswith(comment))


def source(method):
    return BENCHES / ("test_methods.py" if method == "cocotb" else f"{method}.vhd")


def compile_bench(method, fifo, folder, packets=40, seed=7):
    """Analyze and elaborate one testbench, and return the command that runs it."""
    simulator = ["nvc", "--std=2008"]
    if METHODS[method]:
        simulator += options(METHODS[method], "nvc")
    files = [FIFO / "fifo_ram.vhd", FIFO / "fifo_count.vhd", fifo]
    top, generics = "fifo", []
    if method != "cocotb":
        files.append(source(method))
        top, generics = method, [f"-gSEED={seed}", f"-gPACKETS={packets}"]
    for step in (["-a", *map(str, files)], ["-e", *generics, top]):
        subprocess.run([*simulator, *step], cwd=folder, check=True, capture_output=True)
    return [*simulator, "-r", top]


def cocotb_command(command, folder):
    """Add cocotb to a run of NVC, as the runner of cocotb does it."""

    def ask(*question):
        answer = subprocess.run(
            [sys.executable, "-m", "cocotb_tools.config", *question], check=True, capture_output=True, text=True
        )
        return answer.stdout.strip()

    environment = {
        "GPI_USERS": f"{ask('--libpython')};{ask('--pygpi-entry-point')}",
        "PYGPI_PYTHON_BIN": sys.executable,
        "PYTHONPATH": os.pathsep.join([str(BENCHES), *sys.path]),
        "PYTHONDONTWRITEBYTECODE": "1",
        "COCOTB_TEST_MODULES": "test_methods",
        "COCOTB_TOPLEVEL": "fifo",
        "TOPLEVEL_LANG": "vhdl",
        "COCOTB_RESULTS_FILE": f"{folder}/results.xml",
    }
    return [*command, f"--load={ask('--lib-name-path', 'vhpi', 'nvc')}"], environment


def run(method, fifo=GOOD, packets=40, seed=7, repeat=1):
    """Return the verdict, the time to compile and the median time of the runs."""
    with tempfile.TemporaryDirectory() as folder:
        start = time.monotonic()
        command = compile_bench(method, fifo, folder, packets, seed)
        compiling = time.monotonic() - start
        environment = {**os.environ, "SEED": str(seed), "PACKETS": str(packets)}
        if method == "cocotb":
            command, more = cocotb_command(command, folder)
            environment |= more
        times = []
        for _ in range(repeat):
            start = time.monotonic()
            result = subprocess.run(command, cwd=folder, env=environment, capture_output=True, text=True)
            times.append(time.monotonic() - start)
        log = result.stdout + result.stderr
    if FAILED.search(log):
        verdict = "fault"
    elif PASSED.search(log):
        verdict = "pass"
    else:
        sys.exit(f"{method}: neither passed nor failed\n{log[-2000:]}")
    return verdict, compiling, statistics.median(times)


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--seeds", type=int, default=0, help="also try each planted fault with this many seeds")
    arguments = parser.parse_args()
    print(f"{'method':12}{'lines':>6}{'compile':>10}{'40 packets':>12}{'1,000 packets':>15}")
    for method in METHODS:
        verdict, compiling, short = run(method, repeat=9)
        long_verdict, _, long = run(method, packets=1000, repeat=9)
        if (verdict, long_verdict) != ("pass", "pass"):
            sys.exit(f"{method}: the correct FIFO did not pass")
        print(f"{method:12}{code_lines(source(method)):>6}{1000 * compiling:>7.0f} ms{1000 * short:>9.0f} ms{1000 * long:>12.0f} ms")
    if arguments.seeds:
        print(f"\nfaults found with the seeds 1 to {arguments.seeds}")
        for method in METHODS:
            found = []
            for fault in [GOOD, *FAULTS]:
                verdicts = [run(method, fault, seed=seed)[0] for seed in range(1, arguments.seeds + 1)]
                found.append(f"{fault.stem} {verdicts.count('fault')}")
            print(f"{method:12}{', '.join(found)}")


if __name__ == "__main__":
    main()
