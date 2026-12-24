import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


async def reset(dut):
    """Start the clock and hold the reset for two clocks, with every input at 0."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.start.value, dut.last.value = 0, 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0


# listing:test
def next_state(state, start, last):
    """The state that follows, as the diagram in the chapter gives it."""
    if state == "loading":
        return "shifting"
    if state == "shifting" and not last:
        return "shifting"
    return "loading" if start else "idle"


@cocotb.test()
async def follows_the_diagram(dut):
    """Random inputs, with both outputs compared in every clock."""
    await reset(dut)
    rng = random.Random(2026)
    state, used = "idle", set()
    for _ in range(300):
        start, last = rng.randrange(2), rng.randrange(2)
        dut.start.value, dut.last.value = start, last
        await FallingEdge(dut.clk)
        used.add((state, start, last))
        after = next_state(state, start, last)
        got = (int(dut.load.value), int(dut.busy.value))
        assert got == (after == "loading", after != "idle"), (
            f"{state} with start {start} and last {last}: load and busy are {got}"
        )
        state = after
    assert len(used) == 12, "some state never met some pair of inputs"
# end:test
