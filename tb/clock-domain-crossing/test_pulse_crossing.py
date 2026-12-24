"""Tests for a design that takes short pulses into another clock domain."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer


async def start(dut, in_period, out_period, shift):
    dut.in_rst.value = 1
    dut.out_rst.value = 1
    dut.in_pulse.value = 0
    cocotb.start_soon(Clock(dut.in_clk, in_period, unit="ns").start())
    await Timer(shift, unit="ns")
    cocotb.start_soon(Clock(dut.out_clk, out_period, unit="ns").start())
    for _ in range(3):
        await FallingEdge(dut.in_clk)
        await FallingEdge(dut.out_clk)
    dut.out_rst.value = 0
    await FallingEdge(dut.in_clk)
    dut.in_rst.value = 0


async def count_pulses(dut, found):
    while True:
        await RisingEdge(dut.out_clk)
        found[0] += int(dut.out_pulse.value)


async def send(dut, in_period, out_period, shift):
    """Send 100 pulses, each more than one output clock after the last."""
    await start(dut, in_period, out_period, shift)
    rng = random.Random(2026)
    found = [0]
    cocotb.start_soon(count_pulses(dut, found))
    gap = out_period // in_period + 1  # the shortest way from start to start
    for _ in range(100):
        dut.in_pulse.value = 1
        await FallingEdge(dut.in_clk)
        dut.in_pulse.value = 0
        for _ in range(gap - 1 + rng.randint(0, 3)):
            await FallingEdge(dut.in_clk)
    for _ in range(10):
        await FallingEdge(dut.out_clk)
    return found[0]


# listing:tests
@cocotb.test()
async def every_pulse_of_a_fast_clock_arrives(dut):
    assert await send(dut, in_period=10, out_period=46, shift=3) == 100


@cocotb.test()
async def every_pulse_of_a_slow_clock_arrives_once(dut):
    assert await send(dut, in_period=46, out_period=10, shift=3) == 100
# end:tests
