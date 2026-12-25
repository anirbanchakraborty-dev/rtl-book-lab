import random

import cocotb
from cocotb.triggers import Timer
from fixed_point import ONE, rounded


async def check(dut, value):
    dut.value.value = value
    await Timer(1, unit="ns")
    y = dut.y.value.to_signed()
    assert y == rounded(value), f"value={value}: y is {y}, expected {rounded(value)}"


@cocotb.test()
async def every_number_near_the_range(dut):
    """All patterns from -1.25 to 1.25, in which every tie and both limits lie."""
    for value in range(-ONE * 5 // 4, ONE * 5 // 4 + 1):
        await check(dut, value)


@cocotb.test()
async def the_far_ends_and_random_numbers(dut):
    numbers = random.Random(2026)
    for value in (-(2**19), 2**19 - 1, 2**19 - 64, 2**19 - 65):
        await check(dut, value)
    for _ in range(2000):
        await check(dut, numbers.randrange(-(2**19), 2**19))
