from itertools import product

import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def every_row_of_the_truth_table(dut):
    """Try all eight inputs and compare the output with a vote count."""
    wrong = []
    for a, b, c in product((0, 1), repeat=3):
        dut.a.value = a
        dut.b.value = b
        dut.c.value = c
        await Timer(1, unit="ns")
        expected = int(a + b + c >= 2)
        if dut.y.value != expected:
            wrong.append(f"a={a} b={b} c={c}: y is {dut.y.value}, expected {expected}")
    assert not wrong, "; ".join(wrong)
