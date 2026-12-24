import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


# listing:test
@cocotb.test()
async def adds_when_asked(dut):
    """Keep a total in Python beside the design, and compare the two after every clock edge."""
    rng = random.Random(2026)
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.add.value = 0
    dut.amount.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    expected = 0
    for step in range(500):
        rst, add, amount = int(rng.randrange(20) == 0), rng.randrange(2), rng.randrange(16)
        dut.rst.value = rst
        dut.add.value = add
        dut.amount.value = amount
        await FallingEdge(dut.clk)
        if rst:
            expected = 0
        elif add:
            expected = (expected + amount) % 16
        assert dut.total.value == expected, f"step {step}: total is {dut.total.value}, expected {expected:04b}"
# listing:end
