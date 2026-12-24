import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def a_line_is_set(dut):
    dut.a.value = 2
    await Timer(1, unit="ns")
    assert dut.y.value[2] == 1
