"""Weighted traffic in rounds, with silence between them. It reaches every bin."""

import os
import random

import cocotb
from arbiter_coverage import ArbiterCoverage
from cocotb.triggers import ClockCycles, FallingEdge
from covered import CoveredRun
from seeds import seeds
from traffic import active_inputs, pick

TOTAL = ArbiterCoverage(4)

# listing:rounds
# The silence after a round in clocks, and the weight of each length.
QUIET = {0: 2, 4: 1, 12: 2}


@cocotb.test(timeout_time=100, timeout_unit="us")
@cocotb.parametrize(seed=seeds(20))
async def words_in_rounds(dut, seed):
    """All active inputs fall silent together, and then all of them have words again."""
    rng = random.Random(seed)
    run = CoveredRun(dut, rng)
    await run.start()
    active = active_inputs(rng, 4)
    for _ in range(10):
        run.send(active, 6)
        await run.accepted()
        await ClockCycles(dut.clk, pick(rng, QUIET) + 1, FallingEdge)
    await run.bench.drain(run.sent)
    TOTAL.merge(run.coverage)
    dut._log.info("coverage after seed %d: %.1f %%", seed, TOTAL.percent())
    # end:rounds


@cocotb.test(skip="SEED" in os.environ)
async def every_bin_is_reached(dut):
    """The goal of the plan, over all seeds of the sweep."""
    assert not TOTAL.holes(), f"{TOTAL.percent():.1f} % covered, never reached: {TOTAL.holes()}"
