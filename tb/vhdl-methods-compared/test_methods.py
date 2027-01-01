"""The common test of the FIFO in Python with cocotb."""
import os
import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, RisingEdge, gather, with_timeout

SEED = int(os.environ.get("SEED", "7"))
PACKETS = int(os.environ.get("PACKETS", "40"))
DEPTH = 8


# listing:sender
async def send(dut, expected, rng, length, pauses):
    for _ in range(length):
        if pauses and (pause := rng.randint(-4, 5)) > 0:
            await ClockCycles(dut.clk, pause)
        word = rng.randrange(256)
        expected.append(word)
        dut.in_data.value = word
        dut.in_valid.value = 1
        await RisingEdge(dut.clk)
        while dut.in_ready.value != 1:
            await RisingEdge(dut.clk)
        dut.in_valid.value = 0


# end:sender
async def receive(dut, expected, rng, length, pauses, delay=0):
    if delay:
        await ClockCycles(dut.clk, delay)
    for _ in range(length):
        if pauses and (pause := rng.randint(-4, 5)) > 0:
            await ClockCycles(dut.clk, pause)
        dut.out_ready.value = 1
        await RisingEdge(dut.clk)
        while dut.out_valid.value != 1:
            await RisingEdge(dut.clk)
        word, wanted = int(dut.out_data.value), expected.pop(0)
        assert word == wanted, f"{word:02X} came out, expected {wanted:02X}"
        dut.out_ready.value = 0


# listing:flags
async def flags(dut):
    level = 0
    while True:
        await RisingEdge(dut.clk)
        level += dut.in_valid.value == 1 and dut.in_ready.value == 1
        level -= dut.out_valid.value == 1 and dut.out_ready.value == 1
        await FallingEdge(dut.clk)
        assert (dut.in_ready.value == 1) == (level < DEPTH), f"in_ready is {dut.in_ready.value} with {level} words inside"
        assert (dut.out_valid.value == 1) == (level > 0), f"out_valid is {dut.out_valid.value} with {level} words inside"


# end:flags
async def sending(dut, expected, rng):
    for _ in range(PACKETS):
        await send(dut, expected, rng, 10, pauses=True)


async def receiving(dut, expected, rng):
    for _ in range(PACKETS):
        await receive(dut, expected, rng, 10, pauses=True, delay=rng.randint(0, 12))


async def together(dut, sender, receiver):
    await with_timeout(gather(sender, receiver), (600 + 100 * PACKETS) * 50, "ns")


# listing:test
@cocotb.test()
async def the_common_test(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.in_valid.value = 0
    dut.in_data.value = 0
    dut.out_ready.value = 0
    await ClockCycles(dut.clk, 4)
    dut.rst.value = 0
    await RisingEdge(dut.clk)
    cocotb.start_soon(flags(dut))

    expected = []
    out, back = random.Random(f"sender {SEED}"), random.Random(f"receiver {SEED}")
    await together(dut, send(dut, expected, out, 12, False), receive(dut, expected, back, 12, False, delay=20))
    await together(dut, send(dut, expected, out, 48, False), receive(dut, expected, back, 48, False))
    await together(dut, sending(dut, expected, out), receiving(dut, expected, back))
    assert not expected, f"{len(expected)} words never came out"
# end:test
