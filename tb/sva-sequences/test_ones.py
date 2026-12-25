"""Sends words and compares the results. The times between the two are left to the rules in the design."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge


# listing:one_word
async def count_word(dut, word, wait):
    """Offer a word, let the result wait for some clocks, take it and compare it."""
    dut.in_data.value = word
    dut.in_valid.value = 1
    await accepted(dut, dut.in_ready)
    dut.in_valid.value = 0
    dut.in_data.value = word ^ 0xFF

    while dut.out_valid.value == 0:
        await FallingEdge(dut.clk)
    await ClockCycles(dut.clk, wait, rising=False)
    found = int(dut.out_data.value)
    dut.out_ready.value = 1
    await accepted(dut, dut.out_valid)
    dut.out_ready.value = 0
    assert found == word.bit_count(), f"{word:08b} gave {found}"
# end:one_word


async def accepted(dut, other):
    """Wait for the clock edge at which the other side agrees, and go on to the falling edge after it."""
    while other.value == 0:
        await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)


async def start(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.in_valid.value = 0
    dut.in_data.value = 0
    dut.out_ready.value = 0
    await ClockCycles(dut.clk, 2, rising=False)
    dut.rst.value = 0


@cocotb.test(timeout_time=100, timeout_unit="us")
async def results_are_right(dut):
    rng = random.Random(2026)
    await start(dut)
    for word in [0x00, 0xFF, 0x01, 0x80] + [rng.randrange(256) for _ in range(40)]:
        await count_word(dut, word, wait=rng.randrange(4))


# listing:reset
@cocotb.test(timeout_time=100, timeout_unit="us")
async def a_reset_ends_the_count(dut):
    """A reset in the middle of a word, at each distance from its start, and a new word straight after."""
    await start(dut)
    for clocks in range(10):
        dut.in_data.value = 0xFF
        dut.in_valid.value = 1
        await accepted(dut, dut.in_ready)
        dut.in_valid.value = 0
        await ClockCycles(dut.clk, clocks, rising=False)
        dut.rst.value = 1
        await FallingEdge(dut.clk)
        dut.rst.value = 0
        await count_word(dut, 0x0F, wait=1)
# end:reset
