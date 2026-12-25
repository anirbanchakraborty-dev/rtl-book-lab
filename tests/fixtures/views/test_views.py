"""One clock later, `q` is what `d` was."""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


@cocotb.test()
async def follows(dut):
    dut.d.value = 0
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)
    for bit in (1, 0, 1, 1, 0):
        dut.d.value = bit
        await FallingEdge(dut.clk)
        assert int(dut.q.value) == bit
