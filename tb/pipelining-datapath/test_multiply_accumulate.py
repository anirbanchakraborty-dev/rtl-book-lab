"""Send lists of pairs, one behind the other, and compare each sum with Python's."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer


async def reset(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.in_valid.value = 0
    dut.in_a.value = 0
    dut.in_b.value = 0
    dut.in_last.value = 0
    dut.out_ready.value = 0
    for _ in range(2):
        await FallingEdge(dut.clk)
    dut.rst.value = 0


async def run(dut, lists, source=lambda: True, sink=lambda: True):
    """Send all lists and return the sums and the number of clocks."""
    pairs = [
        (a, b, position == len(numbers) - 1)
        for numbers in lists
        for position, (a, b) in enumerate(numbers)
    ]
    position, sums, clock, offered = 0, [], 0, False
    while len(sums) < len(lists):
        if not offered and position < len(pairs):
            offered = source()
        dut.in_valid.value = offered
        if offered:
            a, b, last = pairs[position]
            dut.in_a.value, dut.in_b.value, dut.in_last.value = a, b, last
        dut.out_ready.value = sink()
        await Timer(1, unit="ns")
        if offered and dut.in_ready.value == 1:
            position += 1
            offered = False
        if dut.out_valid.value == 1 and dut.out_ready.value == 1:
            sums.append(int(dut.out_sum.value))
        await FallingEdge(dut.clk)
        clock += 1
        assert clock < 20 * len(pairs) + 100, "the sums do not come out"
    return sums, clock


def random_lists(dut, count, rng):
    top = 2 ** len(dut.in_a) - 1
    return [
        [(rng.randint(0, top), rng.randint(0, top)) for _ in range(rng.randint(1, 12))]
        for _ in range(count)
    ]


# listing:tests
@cocotb.test()
async def one_list_after_the_other(dut):
    await reset(dut)
    sums, _ = await run(dut, [[(1, 2), (3, 4), (5, 6)], [(7, 7)], [(2, 2), (3, 3)]])
    assert sums == [44, 49, 13]


@cocotb.test()
async def every_sum_is_right_when_both_sides_pause(dut):
    rng = random.Random(2026)
    lists = random_lists(dut, 60, rng)
    await reset(dut)
    sums, _ = await run(dut, lists, lambda: rng.random() < 0.6, lambda: rng.random() < 0.6)
    assert sums == [sum(a * b for a, b in numbers) for numbers in lists]
# end:tests


@cocotb.test()
async def a_long_list_takes_one_clock_for_each_pair(dut):
    top = 2 ** len(dut.in_a) - 1
    await reset(dut)
    _, short = await run(dut, [[(top, top)] * 4])
    sums, long = await run(dut, [[(top, top)] * 16])
    assert sums == [16 * top * top]
    assert long - short == 12


@cocotb.test()
async def a_reset_forgets_the_sum(dut):
    await reset(dut)
    dut.in_valid.value = 1
    dut.in_a.value, dut.in_b.value = 3, 3
    for _ in range(20):
        await FallingEdge(dut.clk)
    dut.in_valid.value = 0
    dut.rst.value = 1
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    sums, _ = await run(dut, [[(2, 5), (1, 1)]])
    assert sums == [11]
