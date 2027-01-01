"""The displayed total may be a little old, but it never falls and is never ahead of the visitors."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, Timer


async def visitors(dut, rng, entered):
    while entered[0] < 250:
        dut.enter.value = rng.random() < 0.6
        await RisingEdge(dut.in_clk)
        entered[0] += int(dut.enter.value)
        await FallingEdge(dut.in_clk)
    dut.enter.value = 0


# listing:test
@cocotb.test()
@cocotb.parametrize(periods=[(10, 7), (7, 10), (10, 13), (13, 10)])
async def never_back_and_never_ahead(dut, periods):
    in_period, out_period = periods
    Clock(dut.in_clk, in_period, "ns").start()
    Clock(dut.out_clk, out_period, "ns").start()
    dut.in_rst.value = dut.out_rst.value = 1
    dut.enter.value = 0
    await Timer(5 * max(periods), "ns")
    await FallingEdge(dut.out_clk)
    dut.out_rst.value = 0
    await FallingEdge(dut.in_clk)
    dut.in_rst.value = 0

    entered, before = [0], 0
    cocotb.start_soon(visitors(dut, random.Random(random.random()), entered))
    for _ in range(1000):
        await FallingEdge(dut.out_clk)
        total = int(dut.total.value)
        assert before <= total <= entered[0], f"the display went from {before} to {total}, {entered[0]} entered"
        before = total
    assert before == 250, "the last visitors are never shown"
# end:test
