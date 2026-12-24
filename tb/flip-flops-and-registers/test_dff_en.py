import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


@cocotb.test()
async def samples_only_when_enabled(dut):
    """1,000 rising edges with random data and a random enable."""
    rng = random.Random(2026)
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)

    # There is no reset, so the first edge has to store a known value.
    en, stored = 1, 1
    d = stored
    for edge in range(1000):
        dut.en.value = en
        dut.d.value = d
        if en:
            stored = d
        await FallingEdge(dut.clk)
        actual = int(dut.q.value)
        assert actual == stored, f"edge {edge}: en={en} d={d}, q is {actual}, expected {stored}"
        en, d = rng.randint(0, 1), rng.randint(0, 1)
