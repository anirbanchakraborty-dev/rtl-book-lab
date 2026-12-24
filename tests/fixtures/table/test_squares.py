"""Read every square, two clock edges after asking for it."""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


@cocotb.test()
async def every_square(dut):
    dut.number.value = 0
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)
    for number in range(256):
        dut.number.value = number
        await FallingEdge(dut.clk)
        await FallingEdge(dut.clk)
        assert dut.square.value == number * number
