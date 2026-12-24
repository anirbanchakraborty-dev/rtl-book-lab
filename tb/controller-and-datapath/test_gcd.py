import math
import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


async def reset(dut):
    """Start the clock and hold the reset for two clocks, with every input at 0."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.start.value, dut.a_in.value, dut.b_in.value = 0, 0, 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0


# listing:test
LIMIT = 300  # clocks, more than the slowest pair needs


async def run(dut, a, b):
    """Start the machine on two numbers. Return its answer and the clocks it took."""
    dut.start.value, dut.a_in.value, dut.b_in.value = 1, a, b
    await FallingEdge(dut.clk)
    dut.start.value, dut.a_in.value, dut.b_in.value = 0, 0, 0
    for clocks in range(1, LIMIT):
        if dut.done.value == 1:
            return int(dut.result.value), clocks
        await FallingEdge(dut.clk)
    raise AssertionError(f"gcd({a}, {b}): no answer after {LIMIT} clocks")


@cocotb.test()
async def finds_the_greatest_common_divisor(dut):
    """The answer is the one Python gives, for chosen pairs and for random ones."""
    await reset(dut)
    chosen = [(18, 12), (12, 18), (6, 6), (35, 12), (0, 5), (5, 0), (0, 0), (255, 1), (254, 255)]
    pairs = chosen + [(random.randrange(256), random.randrange(256)) for _ in range(200)]
    for number, (a, b) in enumerate(pairs):
        result, clocks = await run(dut, a, b)
        if number < len(chosen):
            dut._log.info(f"gcd({a}, {b}) = {result} in {clocks} clocks")
        assert result == math.gcd(a, b), f"gcd({a}, {b}) is {math.gcd(a, b)}, not {result}"
        await FallingEdge(dut.clk)
# end:test


@cocotb.test()
async def ignores_a_start_while_busy(dut):
    """A start in the middle of a run changes nothing, and done lasts one clock."""
    await reset(dut)
    dut.start.value, dut.a_in.value, dut.b_in.value = 1, 35, 12
    await FallingEdge(dut.clk)
    dut.a_in.value, dut.b_in.value = 9, 6
    for _ in range(5):
        await FallingEdge(dut.clk)
        assert dut.done.value == 0
    dut.start.value = 0
    for _ in range(LIMIT):
        if dut.done.value == 1:
            break
        await FallingEdge(dut.clk)
    assert dut.done.value == 1, f"no answer after {LIMIT} clocks"
    assert dut.result.value == 1, f"the second start changed the answer to {int(dut.result.value)}"
    await FallingEdge(dut.clk)
    assert dut.done.value == 0, "done lasted more than one clock"
    assert dut.result.value == 1, "the answer was lost after done"
