"""Tests for a FIFO whose two sides have different clocks."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer, with_timeout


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


def some_words(dut, number):
    rng = random.Random(2026)
    return [rng.randrange(2 ** len(dut.in_data)) for _ in range(number)]


# listing:sides
async def source(dut, words, rng, pause):
    for word in words:
        while rng.random() < pause:
            await FallingEdge(dut.in_clk)
        dut.in_valid.value = 1
        dut.in_data.value = word
        await RisingEdge(dut.in_clk)
        while not dut.in_ready.value:
            await RisingEdge(dut.in_clk)
        await FallingEdge(dut.in_clk)
        dut.in_valid.value = 0


async def sink(dut, number, rng, pause):
    taken = []
    while len(taken) < number:
        dut.out_ready.value = rng.random() >= pause
        await RisingEdge(dut.out_clk)
        if dut.out_valid.value and dut.out_ready.value:
            taken.append(int(dut.out_data.value))
        await FallingEdge(dut.out_clk)
    dut.out_ready.value = 0
    return taken
# end:sides


async def cross(dut, in_period, out_period, pause):
    await start(dut, in_period, out_period)
    words = some_words(dut, 300)
    cocotb.start_soon(source(dut, words, random.Random(1), pause))
    taken = sink(dut, len(words), random.Random(2), pause)
    assert await with_timeout(taken, 100, "us") == words
    for _ in range(20):
        await FallingEdge(dut.out_clk)
        assert not dut.out_valid.value, "a word came out twice"


# listing:tests
@cocotb.test()
async def words_cross_from_a_fast_to_a_slow_clock(dut):
    await cross(dut, in_period=10, out_period=46, pause=0.4)


@cocotb.test()
async def words_cross_from_a_slow_to_a_fast_clock(dut):
    await cross(dut, in_period=46, out_period=10, pause=0.4)


@cocotb.test()
async def the_memory_fills_up_and_no_further(dut):
    await start(dut, in_period=10, out_period=10)
    depth = 2 ** int(dut.ADDR_BITS.value)
    words = some_words(dut, 3 * depth)
    cocotb.start_soon(source(dut, words, random.Random(1), pause=0))
    accepted = 0
    for _ in range(5 * depth):
        await RisingEdge(dut.in_clk)
        accepted += int(dut.in_valid.value) and int(dut.in_ready.value)
    assert accepted == depth
    taken = sink(dut, len(words), random.Random(2), pause=0)
    assert await with_timeout(taken, 100, "us") == words
# end:tests


# listing:stream
@cocotb.test()
async def the_round_trip_limits_the_stream(dut):
    await start(dut, in_period=10, out_period=10, shift=3)
    depth = 2 ** int(dut.ADDR_BITS.value)
    trip = 2 * int(dut.STAGES.value) + 1
    cocotb.start_soon(source(dut, some_words(dut, 200), random.Random(1), pause=0))
    dut.out_ready.value = 1
    seen = ""
    for _ in range(60):
        await RisingEdge(dut.out_clk)
        seen += str(int(dut.out_valid.value))
    one_trip = "1" * min(depth, trip) + "0" * (trip - depth)
    assert seen.lstrip("0").startswith(5 * one_trip)
# end:stream
