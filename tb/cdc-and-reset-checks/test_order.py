"""The words of an asynchronous FIFO, for clocks whose edges come close to each other in every possible way."""

import sys
from pathlib import Path

import cocotb

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "asynchronous-fifo"))
from test_async_fifo import cross


# listing:clocks
@cocotb.test()
@cocotb.parametrize(periods=[(10, 7), (7, 10), (10, 13), (13, 10)])
async def every_word_in_order(dut, periods):
    in_period, out_period = periods
    await cross(dut, in_period, out_period, pause=0.3)
# end:clocks
