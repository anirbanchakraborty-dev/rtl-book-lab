"""The tests of the synchronous FIFO, run on every size that a generator wrote."""

import re
import sys
from pathlib import Path

import cocotb

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "synchronous-fifo"))
import test_fifo


# listing:capacity
def capacity(dut):
    """The words the design must hold, read from its name: chisel_fifo_6x8 holds six."""
    return int(re.search(r"(\d+)x\d+$", dut._name).group(1))


test_fifo.capacity = capacity
from test_fifo import *  # noqa: E402, F403
# end:capacity


# listing:rate
@cocotb.test()
async def a_busy_design_keeps_its_rate(dut):
    """A word in every cycle, except for a single place, which is filled in one cycle and emptied in the next."""
    await test_fifo.reset(dut)
    sides = test_fifo.Sides(dut)
    clocks = 3 * capacity(dut) + 20
    expected = clocks if capacity(dut) > 1 else clocks // 2
    await sides.run(clocks, offer=1, take=1)
    assert expected - 4 <= sides.received <= expected
    await sides.run(capacity(dut) + 5, offer=1, take=0)
    before = sides.sent
    await sides.run(clocks, offer=1, take=1)
    assert sides.sent - before >= expected - 4
# end:rate
