"""The quick run, for every change."""

import cocotb
from rounds import rounds
from seed_lists import QUICK
from test_weighted import reset_returns_the_turn  # noqa: F401, cocotb runs an imported test too


# listing:quick
@cocotb.test(timeout_time=100, timeout_unit="us")
@cocotb.parametrize(seed=QUICK)
async def words_in_rounds(dut, seed):
    """The few seeds that together reach every bin."""
    await rounds(dut, seed)
# end:quick
