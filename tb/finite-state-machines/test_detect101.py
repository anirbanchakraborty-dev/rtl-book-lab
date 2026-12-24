import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


async def reset(dut):
    """Start the clock and hold the reset for two clocks, with every input at 0."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.din.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0


# listing:test
@cocotb.test()
async def finds_every_101(dut):
    """The output is 1 in the clock after the last bit of each 101."""
    await reset(dut)
    rng = random.Random(2026)
    seen = ""
    for bit in "10101" + "".join(rng.choice("01") for _ in range(500)):
        dut.din.value = int(bit)
        await FallingEdge(dut.clk)
        seen += bit
        assert dut.found.value == seen.endswith("101"), (
            f"after ...{seen[-5:]} found is {dut.found.value}"
        )
# end:test
