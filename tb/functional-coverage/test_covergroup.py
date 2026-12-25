"""The covergroup of SystemVerilog against the Python record of the same cross."""

import random

import cocotb
from arbiter_coverage import ArbiterCoverage
from cocotb.triggers import ClockCycles, FallingEdge
from covered import CoveredRun
from seeds import seeds
from traffic import active_inputs

TOTAL = ArbiterCoverage(4)


@cocotb.test(timeout_time=100, timeout_unit="us")
@cocotb.parametrize(seed=seeds(20))
async def both_records_agree(dut, seed):
    """After every seed the covergroup has reached the same share of the cross as the Python code."""
    rng = random.Random(seed)
    run = CoveredRun(dut, rng)
    await run.start()
    run.send(active_inputs(rng, 4), 60)
    await run.bench.drain(run.sent)
    await ClockCycles(dut.clk, 2, FallingEdge)
    TOTAL.merge(run.coverage)
    wake = TOTAL.wake
    here = 100 * sum(wake.hits[b] > 0 for b in wake.goals()) / len(wake.goals())
    dut._log.info("seed %d: covergroup %.2f %%, Python %.2f %%", seed, dut.reached.value, here)
    assert abs(dut.reached.value - here) < 0.01
