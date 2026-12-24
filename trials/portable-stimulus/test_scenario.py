import json
import os

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


@cocotb.test()
async def follows_the_scenario(dut):
    with open(os.environ["STEPS"]) as f:
        steps = json.load(f)
    assert len(steps) == 8
    Clock(dut.clk, 10, unit="ns").start()
    dut.rst.value = 1
    dut.en.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    expected = 0
    for _, enable, cycles in steps:
        dut.en.value = enable
        for _ in range(cycles):
            await FallingEdge(dut.clk)
            expected = (expected + enable) % 4
            assert int(dut.count.value) == expected
