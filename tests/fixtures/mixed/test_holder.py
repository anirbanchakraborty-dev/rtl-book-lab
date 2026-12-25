import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


@cocotb.test()
async def adds_three(dut):
    dut.a.value = 0
    Clock(dut.clk, 10, unit="ns").start()
    await FallingEdge(dut.clk)
    for a in range(16):
        dut.a.value = a
        await FallingEdge(dut.clk)
        assert dut.y.value.to_unsigned() == (a + 3) % 16
