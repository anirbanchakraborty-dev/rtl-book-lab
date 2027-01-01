"""The test somebody writes first: five words go in, and five words come out."""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


async def start(dut):
    """Start the clock, and hold the reset until a rising edge has passed in every simulator."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.in_valid.value = 0
    dut.out_ready.value = 0
    for _ in range(2):  # VHDL doesn't count the clock's first step, from unknown to 1, as a rising edge
        await FallingEdge(dut.clk)
    dut.rst.value = 0


# listing:test
@cocotb.test()
async def five_words_in_and_out(dut):
    await start(dut)
    words = [0x11, 0x22, 0x33, 0x44, 0x55]
    for word in words:
        dut.in_valid.value = 1
        dut.in_data.value = word
        await FallingEdge(dut.clk)
    dut.in_valid.value = 0
    dut.out_ready.value = 1
    for word in words:
        assert dut.out_valid.value == 1
        assert dut.out_data.value == word
        await FallingEdge(dut.clk)
    assert dut.out_valid.value == 0
    # end:test
