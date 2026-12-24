import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def every_bit_changes(dut):
    width = len(dut.a)
    dut._log.info(f"the width is {width}")
    for value in (0, 2**width - 1):
        dut.a.value = value
        await Timer(1, unit="ns")
        assert dut.y.value == 2**width - 1 - value
