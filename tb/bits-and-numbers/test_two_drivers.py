from itertools import product

import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def drivers_that_disagree_give_x(dut):
    for a, b in product((0, 1), repeat=2):
        dut.a.value = a
        dut.b.value = b
        await Timer(1, unit="ns")
        expected = str(a) if a == b else "X"
        assert str(dut.y.value) == expected, f"a={a} b={b}: y is {dut.y.value}, expected {expected}"
