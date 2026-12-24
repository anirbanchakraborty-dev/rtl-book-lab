import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def sets(dut):
    dut.s.value = 1
    dut.r.value = 0
    await Timer(1, unit="ns")
    assert int(dut.q.value) == 1
