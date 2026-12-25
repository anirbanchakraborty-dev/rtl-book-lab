import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def looks_only_at_the_output(dut):
    for value in (3, 9, 4):
        dut.clk.value = 0
        dut.a.value = value
        await Timer(5, unit="ns")
        dut.clk.value = 1
        await Timer(5, unit="ns")
        assert int(dut.y.value) == value
