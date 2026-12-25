import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


@cocotb.test()
async def follows(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    for d in range(9):
        dut.d.value = d
        await FallingEdge(dut.clk)
        await FallingEdge(dut.clk)
        assert dut.q.value == d
