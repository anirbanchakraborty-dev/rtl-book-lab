"""Test both multipliers. They differ only in the number of clocks."""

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

    result = int(dut.out_product.value)
    for _ in range(pause):
        await FallingEdge(dut.clk)
        assert dut.out_valid.value == 1
        assert result == int(dut.out_product.value)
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
async def the_product_is_right(dut):
    await reset(dut)
    for a, b in pairs(len(dut.in_a)):
        product, _ = await calculate(dut, a, b)
        assert product == a * b, f"{a} * {b} gave {product}"


@cocotb.test()
async def the_time_does_not_depend_on_the_numbers(dut):
    """One clock for the direct multiplier, one more than the bits for the serial one."""
    width = len(dut.in_a)
    expected = 1 if dut._name == "direct_multiplier" else width + 1
    await reset(dut)
    for a, b in [(0, 0), (1, 1), (2**width - 1, 2**width - 1)]:
        _, clocks = await calculate(dut, a, b)
        assert clocks == expected, f"{a} * {b} took {clocks} clocks"
# end:tests


@cocotb.test()
async def the_product_waits_for_the_sink(dut):
    await reset(dut)
    for pause in range(5):
        product, _ = await calculate(dut, 13, 11, pause)
        assert product == 143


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
    product, _ = await calculate(dut, 7, 9)
    assert product == 63
