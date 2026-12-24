import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


async def send(dut, data):
    """Load a byte, then collect one bit in each of the next eight clocks."""
    dut.load.value, dut.data.value = 1, data
    await FallingEdge(dut.clk)
    dut.load.value, dut.data.value = 0, 0
    bits = ""
    for _ in range(8):
        bits += str(dut.sout.value)
        await FallingEdge(dut.clk)
    return bits


# listing:test
@cocotb.test()
async def sends_the_top_bit_first(dut):
    """Every byte is loaded once and collected from the single output."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)
    order = list(range(256))
    random.Random(2026).shuffle(order)
    for data in order:
        bits = await send(dut, data)
        assert bits == f"{data:08b}", f"the byte {data:08b} went out as {bits}"
# end:test
