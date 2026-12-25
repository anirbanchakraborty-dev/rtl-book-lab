"""The weighted traffic of the last lab, with its coverage. It leaves holes."""

import os
import random

import cocotb
from arbiter_coverage import ArbiterCoverage
from covered import CoveredRun
from seeds import seeds
from traffic import active_inputs

TOTAL = ArbiterCoverage(4)


# listing:before
@cocotb.test(timeout_time=100, timeout_unit="us")
@cocotb.parametrize(seed=seeds(20))
async def weighted_words(dut, seed):
    """The weighted traffic, now with a record of what it reaches."""
    rng = random.Random(seed)
    run = CoveredRun(dut, rng)
    await run.start()
    run.send(active_inputs(rng, 4), 60)
    await run.bench.drain(run.sent)
    TOTAL.merge(run.coverage)
    dut._log.info("coverage after seed %d: %.1f %%", seed, TOTAL.percent())


@cocotb.test(skip="SEED" in os.environ, expect_fail=True)
async def every_bin_is_reached(dut):
    """The goal of the plan, which this traffic misses."""
    assert not TOTAL.holes(), f"{TOTAL.percent():.1f} % covered, never reached: {TOTAL.holes()}"
    # end:before
