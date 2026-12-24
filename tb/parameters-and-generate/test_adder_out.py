import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer


# listing:test
@cocotb.test()
async def answers_now_or_one_edge_later(dut):
    """New numbers while the clock is low; the sum is read before the rising edge and after it."""
    width = len(dut.a)
    registered = int(dut.OUTPUT_REG.value)
    rng = random.Random(2026)
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    before = None
    for step in range(200):
        await FallingEdge(dut.clk)
        a, b = rng.randrange(2**width), rng.randrange(2**width)
        dut.a.value = a
        dut.b.value = b
        await Timer(1, unit="ns")
        expected = before if registered else a + b
        if expected is not None:
            got = int(dut.total.value)
            assert got == expected, f"{a} + {b}, OUTPUT_REG {registered}: {got} before the edge, expected {expected}"
        await Timer(6, unit="ns")
        got = int(dut.total.value)
        assert got == a + b, f"{a} + {b}, OUTPUT_REG {registered}: {got} after the edge"
        before = a + b
# end:test
