"""Readings leave the queue whole and in order, with an alarm for the high ones."""

import random
from collections import deque

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, ReadOnly

DEPTH = 8
LIMIT = 100


async def start(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.in_valid.value = 0
    dut.in_channel.value = 0
    dut.in_level.value = 0
    dut.out_ready.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0


# listing:step
async def step(dut, held, reading=None, take=False):
    """One clock: offer a reading or none, take one or none, and check every output."""
    channel, level = reading or (0, 0)
    dut.in_valid.value = int(reading is not None)
    dut.in_channel.value = channel
    dut.in_level.value = level
    dut.out_ready.value = int(take)
    await ReadOnly()
    assert int(dut.waiting.value) == len(held)
    assert dut.in_ready.value == (len(held) < DEPTH)
    assert dut.out_valid.value == (len(held) > 0)
    if held:
        oldest = (int(dut.out_channel.value), dut.out_level.value.to_signed())
        assert oldest == held[0], f"{oldest} came out in place of {held[0]}"
    alarm = bool(held) and held[0][1] > LIMIT
    assert dut.out_alarm.value == alarm, f"the alarm is {dut.out_alarm.value} for {list(held)[:1]}"
    leaves = take and held
    enters = reading is not None and len(held) < DEPTH
    if leaves:
        held.popleft()
    if enters:
        held.append(reading)
    await FallingEdge(dut.clk)
# end:step


@cocotb.test()
async def the_alarm_follows_the_sign(dut):
    await start(dut)
    held = deque()
    for reading in [(1, 100), (2, 101), (3, -100), (0, -1), (3, 127), (1, -128)]:
        await step(dut, held, reading)
    for _ in range(7):
        await step(dut, held, take=True)


@cocotb.test()
async def random_traffic_keeps_every_reading(dut):
    await start(dut)
    draw = random.Random(2026)
    held = deque()
    fills = set()
    for turn in range(2000):
        busy = 0.8 if turn % 200 < 100 else 0.3
        offer = (draw.randrange(4), draw.randint(-128, 127)) if draw.random() < busy else None
        await step(dut, held, offer, take=draw.random() < 0.5)
        fills.add(len(held))
    assert fills == set(range(DEPTH + 1)), "the queue was never empty or never full"
