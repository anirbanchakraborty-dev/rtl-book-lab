import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


# listing:model
class RegisterModel:
    """Reference model: the stored number after each rising edge."""

    def __init__(self) -> None:
        self.stored = None  # nothing is known until the first load

    def clock_edge(self, en: int, d: int) -> int | None:
        if en:
            self.stored = d
        return self.stored
# end:model


# listing:test
@cocotb.test()
async def matches_the_model_at_every_edge(dut):
    """1,000 rising edges with random data and a random enable."""
    rng = random.Random(2026)
    model = RegisterModel()
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)
    for edge in range(1000):
        en = 1 if edge == 0 else rng.randint(0, 1)
        d = rng.randrange(256)
        dut.en.value = en
        dut.d.value = d
        expected = model.clock_edge(en, d)
        await FallingEdge(dut.clk)
        actual = int(dut.q.value)
        assert actual == expected, f"edge {edge}: en={en} d={d}, q is {actual}, expected {expected}"
# end:test
