"""Readings pass the register slice unchanged, and the peak is the largest level that has left."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, ReadOnly


async def reset(dut):
    """Start the clock and hold the reset for two clocks."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.in_valid.value = 0
    dut.in_channel.value = 0
    dut.in_level.value = 0
    dut.out_ready.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0


def bits(level):
    """The eight bits of a level in two's complement."""
    return level % 256


async def run(dut, readings, offer, take):
    """Send the readings, check each one that leaves, and check the peak after every clock."""
    left = []
    sent = 0
    offering = False
    clocks = 0
    while len(left) < len(readings):
        clocks += 1
        assert clocks < 10 * len(readings) + 20, f"only {len(left)} of {len(readings)} readings left"
        # A source that has offered a reading keeps offering it until it is taken.
        offering = offering or (sent < len(readings) and offer())
        channel, level = readings[sent] if offering else (0, 0)
        dut.in_valid.value = int(offering)
        dut.in_channel.value = channel
        dut.in_level.value = bits(level)
        dut.out_ready.value = int(take())
        await ReadOnly()
        given = offering and dut.in_ready.value == 1
        leaves = dut.out_valid.value == 1 and dut.out_ready.value == 1
        if leaves:
            got = (dut.out_channel.value, dut.out_level.value)
            channel, level = readings[len(left)]
            assert got == (channel, bits(level)), f"reading {len(left)} left as {got[0]} and {got[1]}"
        await FallingEdge(dut.clk)
        if given:
            sent += 1
            offering = False
        if leaves:
            left.append(level)
        assert dut.seen.value == int(bool(left)), f"seen is {dut.seen.value} after {len(left)} readings"
        if left:
            peak = dut.peak.value
            assert peak == bits(max(left)), f"the peak is {peak.to_signed()} after the levels {left[-4:]}"


@cocotb.test()
async def readings_pass_unchanged(dut):
    """Random readings of rising level, with pauses on both sides."""
    rng = random.Random(2026)
    readings = [(rng.randrange(16), level) for level in range(128)]
    await reset(dut)
    await run(dut, readings, lambda: rng.random() < 0.7, lambda: rng.random() < 0.5)


# listing:peak
@cocotb.test()
async def the_peak_has_a_sign(dut):
    """The first level is the peak, even a negative one, and only a larger level replaces it."""
    await reset(dut)
    levels = [-100, -120, -60, 5, -1, 90, 89]
    await run(dut, [(3, level) for level in levels], lambda: True, lambda: True)
    assert dut.peak.value.to_signed() == 90
# end:peak
