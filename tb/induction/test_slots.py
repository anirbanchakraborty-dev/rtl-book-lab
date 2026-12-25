"""The counter of nine slots, against a count kept by the test."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


@cocotb.test()
async def goes_round(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    rng = random.Random(2026)
    dut.en.value = 0
    dut.rst.value = 1
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    expected = 0
    rounds = 0
    for _ in range(100):
        step = int(rng.random() < 0.7)
        dut.en.value = step
        await FallingEdge(dut.clk)
        rounds += step and expected == 8
        expected = (expected + step) % 9
        assert dut.slot.value.to_unsigned() == expected, f"slot is {dut.slot.value}, expected {expected}"
    assert rounds >= 3, "the counter went round too few times"
