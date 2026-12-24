import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer


# listing:test
@cocotb.test()
async def samples_only_at_the_rising_edge(dut):
    """q takes d at each rising edge and ignores d at every other time."""
    rng = random.Random(2026)
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    for edge in range(200):
        await FallingEdge(dut.clk)
        sampled = rng.randint(0, 1)
        dut.d.value = sampled
        await RisingEdge(dut.clk)
        await Timer(1, unit="ns")
        assert int(dut.q.value) == sampled, f"edge {edge}: q did not take d"

        dut.d.value = 1 - sampled  # the clock is still 1
        await Timer(1, unit="ns")
        assert int(dut.q.value) == sampled, f"edge {edge}: q followed d while clk was 1"

        await FallingEdge(dut.clk)
        await Timer(1, unit="ns")
        assert int(dut.q.value) == sampled, f"edge {edge}: q changed while clk was 0"
# end:test
