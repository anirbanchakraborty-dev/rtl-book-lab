"""Test the serial divider."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


async def reset(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.in_valid.value = 0
    dut.out_ready.value = 0
    dut.in_a.value = 0
    dut.in_b.value = 0
    for _ in range(2):
        await FallingEdge(dut.clk)
    dut.rst.value = 0


# listing:calculate
async def calculate(dut, a, b, pause=0):
    """Hand over two numbers and return the result and the clocks it took."""
    top = 2 ** len(dut.in_a) - 1
    assert dut.in_ready.value == 1
    dut.in_a.value = a
    dut.in_b.value = b
    dut.in_valid.value = 1
    await FallingEdge(dut.clk)
    dut.in_valid.value = 0
    dut.in_a.value = a ^ top  # the inputs may change as soon as they were taken
    dut.in_b.value = b ^ top

    clocks = 1  # the edge that took the numbers
    while dut.out_valid.value == 0:
        assert dut.in_ready.value == 0, "ready for new numbers in the middle of the work"
        await FallingEdge(dut.clk)
        clocks += 1
        assert clocks < 100, "no result"

    result = (int(dut.out_quotient.value), int(dut.out_remainder.value))
    for _ in range(pause):
        await FallingEdge(dut.clk)
        assert dut.out_valid.value == 1
        assert result == (int(dut.out_quotient.value), int(dut.out_remainder.value))
    dut.out_ready.value = 1
    await FallingEdge(dut.clk)
    dut.out_ready.value = 0
    return result, clocks
# end:calculate


def pairs(width):
    """All pairs of four-bit numbers, and a choice of pairs for wider ones."""
    top = 2**width - 1
    if width == 4:
        return [(a, b) for a in range(16) for b in range(16)]
    corners = [0, 1, 2, top // 2, top // 2 + 1, top - 1, top]
    rng = random.Random(2026)
    chosen = [(rng.randint(0, top), rng.randint(0, top)) for _ in range(300)]
    return [(a, b) for a in corners for b in corners] + chosen


# listing:tests
@cocotb.test()
async def quotient_and_remainder_are_right(dut):
    await reset(dut)
    for a, b in pairs(len(dut.in_a)):
        if b != 0:
            result, _ = await calculate(dut, a, b)
            assert result == divmod(a, b), f"{a} / {b} gave {result}"


@cocotb.test()
async def a_division_by_zero_has_a_fixed_answer(dut):
    """The quotient is all ones and the remainder is the dividend."""
    top = 2 ** len(dut.in_a) - 1
    await reset(dut)
    for a in (0, 1, 9, top):
        result, _ = await calculate(dut, a, 0)
        assert result == (top, a), f"{a} / 0 gave {result}"
# end:tests


@cocotb.test()
async def the_time_does_not_depend_on_the_numbers(dut):
    top = 2 ** len(dut.in_a) - 1
    await reset(dut)
    for a, b in [(0, 1), (top, 1), (1, top), (top, 0)]:
        _, clocks = await calculate(dut, a, b)
        assert clocks == len(dut.in_a) + 1, f"{a} / {b} took {clocks} clocks"


@cocotb.test()
async def the_result_waits_for_the_sink(dut):
    await reset(dut)
    for pause in range(5):
        result, _ = await calculate(dut, 13, 5, pause)
        assert result == (2, 3)


@cocotb.test()
async def a_reset_ends_the_work(dut):
    await reset(dut)
    dut.in_valid.value = 1
    await FallingEdge(dut.clk)
    dut.in_valid.value = 0
    dut.rst.value = 1
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    assert dut.in_ready.value == 1
    assert dut.out_valid.value == 0
    result, _ = await calculate(dut, 14, 4)
    assert result == (3, 2)
