import random
from pathlib import Path

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge

EXPECTED = Path(__file__).with_name("expected_trace.txt")


@cocotb.test()
async def every_simulator_agrees(dut):
    """Write the values seen at 40 edges and compare them with one shared file."""
    choose = random.Random(1)
    Clock(dut.clk, 10, unit="ns").start()
    dut.rst.value = 1
    dut.en.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0

    lines = ["edge enable count"]
    for edge in range(1, 41):
        enable = choose.randint(0, 1)
        dut.en.value = enable
        await FallingEdge(dut.clk)
        lines.append(f"{edge:4} {enable:6} {int(dut.count.value):5}")
    trace = "\n".join(lines) + "\n"
    Path("trace.txt").write_text(trace)
    assert trace == EXPECTED.read_text(), f"trace.txt differs from {EXPECTED.name}"
