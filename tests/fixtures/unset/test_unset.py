import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def starts_at_a_random_value(dut):
    dut.clk.value = 0
    dut.load.value = 0
    await Timer(1, "ns")
    assert int(dut.value.value) != 0
