import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def follows(dut):
    for value in (0, 1):
        dut.a.value = value
        await Timer(1, unit="ns")
        assert dut.y.value == value
