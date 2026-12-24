import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer


# listing:noclock
@cocotb.test()
async def resets_without_a_clock(dut):
    """The clock stands still, and the reset alone clears the register."""
    dut.clk.value = 0
    dut.en.value = 0
    dut.d.value = 215
    dut.rst.value = 0
    await Timer(5, unit="ns")
    dut.rst.value = 1
    await Timer(1, unit="ns")
    assert dut.q.value == 0, f"rst=1 with no clock edge, q is {dut.q.value}, expected 0"
# end:noclock


@cocotb.test()
async def matches_the_model_at_every_edge(dut):
    """1,000 periods with random data, enable and reset, checked before and after each edge."""
    rng = random.Random(2026)
    stored = 0
    dut.rst.value = 1
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)
    for edge in range(1000):
        rst = 1 if edge == 0 else int(rng.random() < 0.1)
        en = rng.randint(0, 1)
        d = rng.randrange(256)
        dut.rst.value = rst
        dut.en.value = en
        dut.d.value = d
        if rst:
            stored = 0
        await Timer(1, unit="ns")
        assert dut.q.value == stored, f"before edge {edge}: rst={rst}, q is {dut.q.value}, expected {stored}"
        if en and not rst:
            stored = d
        await FallingEdge(dut.clk)
        assert dut.q.value == stored, f"edge {edge}: rst={rst} en={en} d={d}, q is {dut.q.value}, expected {stored}"
