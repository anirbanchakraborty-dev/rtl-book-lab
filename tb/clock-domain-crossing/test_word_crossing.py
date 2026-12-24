"""Tests for a design that takes whole words into another clock domain."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer
from cocotb.utils import get_sim_time


async def start(dut, in_period, out_period, shift=3):
    dut.in_rst.value = 1
    dut.out_rst.value = 1
    dut.in_valid.value = 0
    dut.in_data.value = 0
    dut.out_ready.value = 0
    cocotb.start_soon(Clock(dut.in_clk, in_period, unit="ns").start())
    await Timer(shift, unit="ns")
    cocotb.start_soon(Clock(dut.out_clk, out_period, unit="ns").start())
    for _ in range(3):
        await FallingEdge(dut.in_clk)
        await FallingEdge(dut.out_clk)
    dut.out_rst.value = 0
    await FallingEdge(dut.in_clk)
    dut.in_rst.value = 0


# listing:sides
async def source(dut, words, rng, pause):
    """Offer the words one after the other, in the domain of in_clk."""
    for word in words:
        while rng.random() < pause:
            await FallingEdge(dut.in_clk)
        dut.in_valid.value = 1
        dut.in_data.value = word
        await RisingEdge(dut.in_clk)
        while not dut.in_ready.value:
            await RisingEdge(dut.in_clk)
        await FallingEdge(dut.in_clk)
        # The word is handed over, so the input is free to change.
        dut.in_valid.value = 0
        dut.in_data.value = rng.randint(0, 2 ** len(dut.in_data) - 1)


async def sink(dut, count, rng, pause):
    """Take the words and note the time of each, in the domain of out_clk."""
    taken, times = [], []
    while len(taken) < count:
        await FallingEdge(dut.out_clk)
        dut.out_ready.value = int(rng.random() >= pause)
        await RisingEdge(dut.out_clk)
        if dut.out_valid.value and dut.out_ready.value:
            taken.append(int(dut.out_data.value))
            times.append(get_sim_time("ns"))
    return taken, times
# end:sides


async def cross(dut, in_period, out_period, pause):
    await start(dut, in_period, out_period)
    rng = random.Random(2026)
    top = 2 ** len(dut.in_data) - 1
    words = [rng.randint(0, top) for _ in range(200)]
    cocotb.start_soon(source(dut, words, random.Random(1), pause))
    taken, times = await sink(dut, len(words), random.Random(2), pause)
    assert taken == words
    for _ in range(20):
        await RisingEdge(dut.out_clk)
        assert not dut.out_valid.value, "a word came out twice"
        dut.out_ready.value = 1
    return times


# listing:tests
@cocotb.test()
async def words_cross_from_a_fast_to_a_slow_clock(dut):
    await cross(dut, in_period=10, out_period=46, pause=0.4)


@cocotb.test()
async def words_cross_from_a_slow_to_a_fast_clock(dut):
    await cross(dut, in_period=46, out_period=10, pause=0.4)


@cocotb.test()
async def each_word_waits_for_a_round_trip(dut):
    times = await cross(dut, in_period=10, out_period=10, pause=0)
    stages = int(dut.STAGES.value)
    gaps = {round((b - a) / 10) for a, b in zip(times, times[1:])}
    assert gaps == {2 * stages + 1}
# end:tests
