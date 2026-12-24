import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer


# listing:test
@cocotb.test()
async def counts_the_seconds_of_a_minute(dut):
    """Two minutes of ticks, with idle clocks between them at random."""
    rng = random.Random(2026)
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.tick.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    expected = 0
    while expected < 125:
        tick = rng.randrange(2)
        dut.tick.value = tick
        await Timer(1, unit="ns")
        minute = int(tick == 1 and expected % 60 == 59)
        assert dut.minute.value == minute, f"second {expected % 60}, tick {tick}: minute is {dut.minute.value}"
        await FallingEdge(dut.clk)
        expected += tick
        shown = 10 * int(dut.tens.value) + int(dut.ones.value)
        assert shown == expected % 60, f"after {expected} ticks the digits show {shown}"
# end:test
