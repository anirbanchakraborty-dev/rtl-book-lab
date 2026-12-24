import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def both_ways(dut):
    dut.a.value, dut.b.value, dut.pick.value = 0, 1, 1
    await Timer(1, unit="ns")
    assert dut.y.value == 1
    dut.pick.value = 0
    await Timer(1, unit="ns")
    assert dut.y.value == 0
