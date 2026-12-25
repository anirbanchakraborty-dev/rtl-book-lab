"""The tests of the first plan: one feature at a time, each with values chosen by hand."""

from collections import Counter

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge
from coverage_record import Coverage

REACHED = Counter()


async def start(dut):
    """Start the clock and the record, and leave the reset with silent inputs."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    coverage = Coverage(dut, REACHED)
    dut.rst.value = 1
    dut.out_ready.value = 1
    offer(dut, {})
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    cocotb.start_soon(coverage.watch())


def offer(dut, words):
    """Offer the words of a dictionary from input number to word."""
    width = len(dut.out_data)
    dut.in_valid.value = sum(1 << i for i in words)
    dut.in_data.value = sum(word << i * width for i, word in words.items())


def output(dut):
    """The input number and the word at the output, or None when it is empty."""
    if dut.out_valid.value == 0:
        return None
    return int(dut.out_source.value), int(dut.out_data.value)


# listing:tests
@cocotb.test()
async def each_input_delivers_a_word(dut):
    await start(dut)
    for i in range(len(dut.in_valid)):
        offer(dut, {i: 0x50 + i})
        await FallingEdge(dut.clk)
        assert output(dut) == (i, 0x50 + i)


@cocotb.test()
async def busy_inputs_take_turns(dut):
    await start(dut)
    lines = len(dut.in_valid)
    offer(dut, {i: 0x60 + i for i in range(lines)})
    for clock in range(3 * lines):
        await FallingEdge(dut.clk)
        assert output(dut) == (clock % lines, 0x60 + clock % lines)


@cocotb.test()
async def a_word_waits_for_the_sink(dut):
    await start(dut)
    dut.out_ready.value = 0
    offer(dut, {0: 0x70})
    await FallingEdge(dut.clk)
    offer(dut, {})
    for _ in range(5):
        assert output(dut) == (0, 0x70)
        await FallingEdge(dut.clk)
    dut.out_ready.value = 1
    await FallingEdge(dut.clk)
    assert output(dut) is None


@cocotb.test()
async def reset_empties_the_output(dut):
    await start(dut)
    dut.out_ready.value = 0
    offer(dut, {0: 0x80})
    await FallingEdge(dut.clk)
    assert output(dut) == (0, 0x80)
    offer(dut, {})
    dut.rst.value = 1
    await FallingEdge(dut.clk)
    assert output(dut) is None
# end:tests


# listing:gap
@cocotb.test()
async def two_situations_were_never_reached(dut):
    """The record of the four tests above, which run first."""
    assert Coverage(dut, REACHED).missing() == [
        "an input offers while the output is stalled",
        "the input that is next in turn is silent",
    ]
# end:gap
