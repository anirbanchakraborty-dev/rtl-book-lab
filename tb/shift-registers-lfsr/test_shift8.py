import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


# listing:test
@cocotb.test()
async def the_newest_bit_enters_on_the_right(dut):
    """Random bits, with the last eight kept in a list, oldest first."""
    rng = random.Random(2026)
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    bits = [0] * 8
    for step in range(1000):
        rst = int(step < 2 or rng.random() < 0.01)
        en, sin = rng.randrange(2), rng.randrange(2)
        dut.rst.value, dut.en.value, dut.sin.value = rst, en, sin
        await FallingEdge(dut.clk)
        old = "".join(str(bit) for bit in bits)
        if rst:
            bits = [0] * 8
        elif en:
            bits = bits[1:] + [sin]
        if step > 1:
            expected = "".join(str(bit) for bit in bits)
            assert str(dut.q.value) == expected, f"{old} with en {en} and sin {sin}: the next value is {dut.q.value}, expected {expected}"
# end:test
