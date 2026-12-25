"""The full run, before a change is shared, and each night with fresh seeds."""

import os

import cocotb
from ranking import rank
from rounds import rounds
from seed_lists import QUICK, block
from test_weighted import reset_returns_the_turn  # noqa: F401, cocotb runs an imported test too

REPORTS = []


# listing:full
@cocotb.test(timeout_time=100, timeout_unit="us")
@cocotb.parametrize(seed=block(20))
async def words_in_rounds(dut, seed):
    """All seeds of the sweep, or a block of fresh ones."""
    report = await rounds(dut, seed)
    REPORTS.append(report)
    dut._log.info("seed %d: %d bins in %d clocks", seed, len(report.reached), report.clocks)


@cocotb.test(skip="SEED" in os.environ or "FIRST" in os.environ)
async def the_quick_list_is_current(dut):
    """The seeds of the quick run are still the ones that the ranking chooses."""
    assert len(REPORTS) == 20, f"only {len(REPORTS)} of 20 seeds finished, so there is nothing to rank"
    assert rank(REPORTS) == QUICK, f"the ranking chooses the seeds {rank(REPORTS)}, and QUICK holds {QUICK}"
# end:full
