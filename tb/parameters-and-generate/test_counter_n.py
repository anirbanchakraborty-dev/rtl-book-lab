import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer


# listing:test
@cocotb.test()
async def counts_through_every_value(dut):
    """Past the largest count and back to 0, with the enable now and then at 0."""
    size = 2 ** len(dut.count)
    rng = random.Random(2026)
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.en.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    expected = 0
    while expected < size + 3:
        en = int(rng.randrange(8) > 0)
        dut.en.value = en
        await FallingEdge(dut.clk)
        expected += en
        assert dut.count.value == expected % size, (
            f"{len(dut.count)} bits, after {expected} enabled edges: the count is {dut.count.value}"
        )
# end:test
