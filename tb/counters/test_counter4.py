import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer


# listing:test
@cocotb.test()
async def counts_only_while_enabled(dut):
    """An enable of 0 or 1 at random, for 200 edges, against a number kept in Python."""
    rng = random.Random(2026)
    dut.rst.value = 1
    dut.en.value = 0
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    expected = 0
    for step in range(200):
        en = rng.randrange(2)
        dut.en.value = en
        await Timer(1, unit="ns")
        carry = int(en == 1 and expected == 15)
        assert dut.carry.value == carry, f"count {expected}, en {en}: carry is {dut.carry.value}, expected {carry}"
        await FallingEdge(dut.clk)
        old, expected = expected, (expected + en) % 16
        assert dut.count.value == expected, f"count {old}, en {en}: the next count is {int(dut.count.value)}, expected {expected}"
# end:test
