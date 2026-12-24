import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def all_ones(dut):
    dut.a.value = 1
    dut.b.value = 1
    dut.c.value = 1
    await Timer(1, unit="ns")
    assert dut.y.value == 1
