import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer


# listing:test
@cocotb.test()
async def wraps_after_the_last_value(dut):
    """The enable at random for four rounds, against a number kept in Python."""
    size = int(dut.MODULUS.value)
    assert len(dut.count) == len(f"{size - 1:b}"), f"{len(dut.count)} bits for {size} values"
    rng = random.Random(2026)
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.en.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    expected = 0
    for step in range(8 * size):
        en = rng.randrange(2)
        dut.en.value = en
        await Timer(1, unit="ns")
        last = int(en == 1 and expected == size - 1)
        assert dut.last.value == last, f"value {expected}, en {en}: last is {dut.last.value}, expected {last}"
        await FallingEdge(dut.clk)
        old, expected = expected, (expected + en) % size
        assert dut.count.value == expected, f"value {old}, en {en}: the next is {dut.count.value}, expected {expected}"
# end:test
