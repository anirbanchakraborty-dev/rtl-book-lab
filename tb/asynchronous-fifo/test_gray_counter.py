"""Tests for a counter that also shows its value in Gray code."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


async def start(dut):
    dut.rst.value = 1
    dut.enable.value = 0
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0


# listing:tests
@cocotb.test()
async def one_bit_changes_in_every_step(dut):
    await start(dut)
    dut.enable.value = 1
    last = int(dut.gray.value)
    codes = {last}
    steps = 2 ** len(dut.gray)
    for _ in range(steps):
        await FallingEdge(dut.clk)
        code = int(dut.gray.value)
        assert (code ^ last).bit_count() == 1
        codes.add(code)
        last = code
    assert len(codes) == steps, "a code came twice"
    assert last == 0, "the last code leads back to the first one"


@cocotb.test()
async def the_gray_code_belongs_to_the_count(dut):
    await start(dut)
    rng = random.Random(2026)
    count = 0
    for _ in range(300):
        enable = rng.randint(0, 1)
        dut.enable.value = enable
        await FallingEdge(dut.clk)
        count = (count + enable) % 2 ** len(dut.bin)
        assert dut.bin.value == count
        assert dut.gray.value == count ^ (count >> 1)
# end:tests
