import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def looks_at_nothing(dut):
    dut.clk.value = 0
    await Timer(10, unit="ns")
