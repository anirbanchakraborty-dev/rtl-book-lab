import random

import cocotb
from cocotb.triggers import Timer

ALL_ONES = 2**64 - 1


# listing:check
async def check(dut, x):
    """Apply one input, wait for the outputs to settle, and compare."""
    dut.x.value = x
    await Timer(1, unit="ns")
    expected = x.bit_count()
    assert dut.count.value == expected, f"x={x:016x}: count is {dut.count.value}, expected {expected}"
# end:check


# listing:random
@cocotb.test()
async def random_sample(dut):
    """Try 10,000 inputs drawn at random from the 2**64 there are."""
    rng = random.Random(1)
    for _ in range(10_000):
        await check(dut, rng.getrandbits(64))
# end:random


# listing:chosen
@cocotb.test()
async def chosen_inputs(dut):
    """Try the two extremes and every input with exactly one bit set."""
    await check(dut, 0)
    await check(dut, ALL_ONES)
    for i in range(64):
        await check(dut, 1 << i)
# end:chosen
