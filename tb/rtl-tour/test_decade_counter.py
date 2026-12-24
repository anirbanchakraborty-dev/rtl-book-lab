import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


# listing:model
class DecadeCounterModel:
    """Reference model: what the count should be after each rising edge."""

    def __init__(self) -> None:
        self.count = 0

    def reset(self) -> None:
        self.count = 0

    def clock_edge(self, enable: bool) -> int:
        if enable:
            self.count = 0 if self.count == 9 else self.count + 1
        return self.count
# end:model


# listing:reset
async def reset(dut):
    """Hold reset for two falling edges, so that a full rising edge sees it."""
    Clock(dut.clk, 10, unit="ns").start(start_high=False)
    dut.rst.value = 1
    dut.en.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    assert dut.count.value == 0, "reset did not clear the count"
    dut.rst.value = 0
# end:reset


# The enable and the count of the chapter's trace table, edge by edge.
TABLE = [(1, 1), (1, 2), (1, 3), (0, 3), (1, 4), (1, 5), (1, 6)]
TABLE += [(1, 7), (1, 8), (1, 9), (0, 9), (1, 0), (1, 1), (1, 2)]


@cocotb.test()
async def the_trace_table(dut):
    """Follow the fourteen edges that the chapter works through by hand."""
    await reset(dut)
    for edge, (enable, count) in enumerate(TABLE, start=1):
        dut.en.value = enable
        await FallingEdge(dut.clk)
        actual = int(dut.count.value)
        assert actual == count, f"edge {edge}: count is {actual}, expected {count}"


# listing:test
EDGES = 1000
P = 0.5  # probability that the enable is 1 at an edge
SEED = 2026


@cocotb.test()
async def count_follows_the_model(dut):
    """Drive a random enable and compare the count after every edge."""
    choose = random.Random(SEED)
    model = DecadeCounterModel()
    await reset(dut)
    model.reset()

    for edge in range(1, EDGES + 1):
        enable = choose.random() < P
        dut.en.value = int(enable)
        await FallingEdge(dut.clk)
        expected = model.clock_edge(enable)
        actual = int(dut.count.value)
        assert actual == expected, f"edge {edge}: count is {actual}, expected {expected}"
# end:test
