"""Tests for a chain of registers that takes one bit into another clock domain."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer


async def start(dut):
    dut.rst.value = 1
    dut.d.value = 1
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    for _ in range(3):
        await FallingEdge(dut.clk)
    assert dut.q.value == 0, "the reset does not clear the output"
    dut.d.value = 0
    dut.rst.value = 0


# listing:tests
@cocotb.test()
async def the_output_follows_after_a_fixed_number_of_clocks(dut):
    await start(dut)
    stages = int(dut.STAGES.value)
    rng = random.Random(2026)
    seen = [0] * stages
    for _ in range(300):
        # The input changes between two clock edges, at no fixed time.
        await Timer(rng.randint(1, 4), unit="ns")
        value = rng.randint(0, 1)
        dut.d.value = value
        await RisingEdge(dut.clk)
        seen.append(value)
        await FallingEdge(dut.clk)
        assert dut.q.value == seen[-stages]
# end:tests
