"""Compares the clocks at which the simulator reports a failure with the clocks worked out in forms.py."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge
from forms import FORMS, NAMES, failing_clocks

CLOCKS = 2000
# listing:wrong
# Verilator 5.054 builds these four and gets their failures wrong. A later version may put one right,
# and then this test fails and says so.
WRONG = {"either", "once_or_twice", "throughout_b", "range_first"}
# end:wrong


@cocotb.test(timeout_time=100, timeout_unit="us")
async def forms_agree(dut):
    """Two thousand clocks of random values, with every rule watched."""
    rng = random.Random(2026)
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.a.value = 0
    dut.b.value = 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0

    a, b = [], []
    reported = [set() for _ in NAMES]
    before = int(dut.failed.value)
    for clock in range(CLOCKS):
        a.append(int(rng.random() < 0.5))
        b.append(int(rng.random() < 0.5))
        dut.a.value = a[-1]
        dut.b.value = b[-1]
        await FallingEdge(dut.clk)
        now = int(dut.failed.value)
        for bit, clocks in enumerate(reported):
            if (now ^ before) >> bit & 1:
                clocks.add(clock)
        before = now

    disagree = set()
    for name, form, found in zip(NAMES, FORMS, reported, strict=True):
        found = {clock for clock in found if clock < CLOCKS - 20}
        due = {clock for clock in failing_clocks(form, a, b) if clock < CLOCKS - 20}
        dut._log.info(
            "%-19s due at %4d clocks, missed %4d, false %4d", name, len(due), len(due - found), len(found - due)
        )
        assert due, f"no attempt of {name} failed, so nothing was compared"
        if found != due:
            disagree.add(name)
    assert disagree == WRONG, f"the simulator disagrees on {sorted(disagree)}, and {sorted(WRONG)} were expected"
