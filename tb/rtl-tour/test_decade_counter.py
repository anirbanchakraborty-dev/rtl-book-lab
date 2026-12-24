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


# listing:test
EDGES = 1000
P = 0.5  # probability that the enable is 1 at an edge
SEED = 2026


@cocotb.test()
async def count_follows_the_model(dut):
    """Drive a random enable and compare the count after every edge."""
    choose = random.Random(SEED)
    model = DecadeCounterModel()
    Clock(dut.clk, 10, unit="ns").start()

    dut.rst.value = 1
    dut.en.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    model.reset()
    assert dut.count.value == model.count, "reset did not clear the count"
    dut.rst.value = 0

    for edge in range(1, EDGES + 1):
        enable = choose.random() < P
        dut.en.value = int(enable)
        await FallingEdge(dut.clk)
        expected = model.clock_edge(enable)
        actual = int(dut.count.value)
        assert actual == expected, f"edge {edge}: count is {actual}, expected {expected}"
# end:test
