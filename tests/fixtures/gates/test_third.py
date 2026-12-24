import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def every_value(dut):
    for sel in range(4):
        dut.sel.value = sel
        await Timer(1, unit="ns")
        assert dut.y.value == int(sel == 2), f"sel={sel}: y is {dut.y.value}"
