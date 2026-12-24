import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


# listing:test
@cocotb.test()
async def swaps_at_every_edge(dut):
    """Load two numbers, then let them change places for four edges."""
    rng = random.Random(2026)
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)
    pairs = [(3, 5)] + [(rng.randrange(256), rng.randrange(256)) for _ in range(200)]
    for a, b in pairs:
        dut.load.value = 1
        dut.a_in.value = a
        dut.b_in.value = b
        await FallingEdge(dut.clk)
        dut.load.value = 0
        assert (int(dut.a.value), int(dut.b.value)) == (a, b), "the pair did not load"
        for edge in range(4):
            await FallingEdge(dut.clk)
            a, b = b, a
            actual = (int(dut.a.value), int(dut.b.value))
            assert actual == (a, b), f"swap {edge}: (a, b) is {actual}, expected {(a, b)}"
# end:test
