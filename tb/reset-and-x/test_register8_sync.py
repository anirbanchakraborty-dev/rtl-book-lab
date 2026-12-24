import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, Timer


# listing:model
class RegisterModel:
    """Reference model: a register whose reset is read at the edge, before the enable."""

    def __init__(self) -> None:
        self.stored = None  # nothing is known until the first reset

    def clock_edge(self, rst: int, en: int, d: int) -> int | None:
        if rst:
            self.stored = 0
        elif en:
            self.stored = d
        return self.stored
# end:model


@cocotb.test()
async def matches_the_model_at_every_edge(dut):
    """1,000 rising edges with random data, enable and reset, the first with reset at 1."""
    rng = random.Random(2026)
    model = RegisterModel()
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)
    for edge in range(1000):
        rst = 1 if edge == 0 else int(rng.random() < 0.1)
        en = rng.randint(0, 1)
        d = rng.randrange(256)
        dut.rst.value = rst
        dut.en.value = en
        dut.d.value = d
        expected = model.clock_edge(rst, en, d)
        await FallingEdge(dut.clk)
        actual = dut.q.value
        assert actual == expected, f"edge {edge}: rst={rst} en={en} d={d}, q is {actual}, expected {expected}"


# listing:between
@cocotb.test()
async def ignores_a_reset_between_edges(dut):
    """A reset that comes and goes while clk is 0 changes nothing."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    dut.en.value = 1
    dut.d.value = 215
    await FallingEdge(dut.clk)
    dut.en.value = 0
    dut.rst.value = 1
    await Timer(2, unit="ns")
    assert dut.q.value == 215, f"rst=1 between edges, q is {dut.q.value}, expected 215"
    dut.rst.value = 0
    await FallingEdge(dut.clk)
    assert dut.q.value == 215, f"rst back to 0 before the edge, q is {dut.q.value}, expected 215"
# end:between
