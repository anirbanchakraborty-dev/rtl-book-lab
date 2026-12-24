"""half_adder adds two bits."""

import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def every_row(dut):
    """Try all 4 rows of the truth table."""
    for row in range(4):
        a, b = row >> 1, row & 1
        dut.a.value = a
        dut.b.value = b
        await Timer(1, unit="ns")
        total = 2 * int(dut.carry.value) + int(dut.sum.value)
        assert total == a + b, f"{a} + {b}: carry {dut.carry.value} sum {dut.sum.value}"
