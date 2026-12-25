"""One run of the traffic in rounds, and the report that is kept of it."""

import random

from cocotb.triggers import ClockCycles, FallingEdge
from cocotb.utils import get_sim_time
from covered import CoveredRun
from ranking import Report
from streaks import StreakCoverage
from traffic import active_inputs, pick

QUIET = {0: 2, 4: 1, 12: 2}


# listing:rounds
async def rounds(dut, seed):
    """Play the traffic that belongs to a seed, and report what it reached."""
    start = get_sim_time("ns")
    rng = random.Random(seed)
    run = CoveredRun(dut, rng)
    run.coverage = StreakCoverage(4)
    await run.start()
    active = active_inputs(rng, 4)
    for _ in range(10):
        run.send(active, 6)
        await run.accepted()
        await ClockCycles(dut.clk, pick(rng, QUIET) + 1, FallingEdge)
    await run.bench.drain(run.sent)
    clocks = round((get_sim_time("ns") - start) / 10)
    return Report(seed, clocks, run.coverage.reached())
# end:rounds
