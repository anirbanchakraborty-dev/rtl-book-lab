import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge
from fixed_point import rounded


async def start(dut):
    dut.reset.value = 1
    dut.valid.value = 0
    dut.first.value = 0
    dut.x.value = 0
    dut.c.value = 0
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start(start_high=False))
    for _ in range(3):
        await FallingEdge(dut.clk)
    dut.reset.value = 0


async def add_up(dut, pairs, numbers=None):
    """Send the pairs, with pauses if `numbers` is given, and check every sum."""
    exact = 0
    for i, (x, c) in enumerate(pairs):
        while numbers and numbers.random() < 0.3:
            dut.valid.value = 0
            dut.first.value = numbers.randrange(2)
            dut.x.value = numbers.randrange(-128, 128)
            dut.c.value = numbers.randrange(-128, 128)
            before = int(dut.total.value)
            await FallingEdge(dut.clk)
            assert int(dut.total.value) == before, "the total moved without valid"
        dut.valid.value = 1
        dut.first.value = int(i == 0)
        dut.x.value = x
        dut.c.value = c
        await FallingEdge(dut.clk)
        exact += x * c
        total, y = dut.total.value.to_signed(), dut.y.value.to_signed()
        assert total == exact, f"after {x} * {c}: total is {total}, expected {exact}"
        assert y == rounded(exact), f"after {x} * {c}: y is {y}, expected {rounded(exact)}"


@cocotb.test()
async def a_sum_worked_by_hand(dut):
    """0.5 * 0.75 + (-0.25) * 0.5 + (-1) * 0.125 = 0.125"""
    await start(dut)
    await add_up(dut, [(64, 96), (-32, 64), (-128, 16)])
    assert dut.y.value.to_signed() == 16


@cocotb.test()
async def random_sums_with_pauses(dut):
    numbers = random.Random(2026)
    await start(dut)
    for _ in range(300):
        pairs = [(numbers.randrange(-128, 128), numbers.randrange(-128, 128)) for _ in range(16)]
        await add_up(dut, pairs, numbers)


@cocotb.test()
async def the_largest_sums(dut):
    """Thirty-one products of -1 and -1, and as many of -1 and 127/128, still fit."""
    await start(dut)
    await add_up(dut, [(-128, -128)] * 31)
    await add_up(dut, [(-128, 127)] * 31)


@cocotb.test()
async def reset_clears_the_total(dut):
    await start(dut)
    await add_up(dut, [(100, 100)])
    dut.reset.value = 1
    await FallingEdge(dut.clk)
    assert int(dut.total.value) == 0
