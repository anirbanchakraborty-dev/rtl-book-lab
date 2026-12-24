import math

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


# listing:test
@cocotb.test()
async def every_height_matches_the_sine(dut):
    """The test works the sine out again, so it checks the file as well as the design."""
    dut.angle.value = 0
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)
    for angle in range(256):
        dut.angle.value = angle
        await FallingEdge(dut.clk)
        expected = round(127.5 + 127.5 * math.sin(2 * math.pi * angle / 256))
        assert dut.height.value == expected, f"angle {angle}"
# end:test
