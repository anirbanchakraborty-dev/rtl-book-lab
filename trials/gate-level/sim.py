"""Run the shared counter test on a netlist: sim.py SIMULATOR BUILD FILE..."""

import sys
from pathlib import Path

from cocotb_tools.runner import get_runner

FIXTURE = Path(__file__).resolve().parents[2] / "tests" / "fixtures" / "good"
sys.path.insert(0, str(FIXTURE))

simulator, build = sys.argv[1], Path(sys.argv[2]).resolve()
runner = get_runner(simulator)
runner.build(
    sources=[Path(name).resolve() for name in sys.argv[3:]],
    hdl_toplevel="counter",
    build_dir=build,
    always=True,
    timescale=("1ns", "1ps"),
    build_args=["-Wno-fatal"] if simulator == "verilator" else [],
)
runner.test(
    hdl_toplevel="counter",
    test_module="test_counter",
    build_dir=build,
    test_dir=build,
    results_xml=str(build / "results.xml"),
    timescale=("1ns", "1ps"),
)
