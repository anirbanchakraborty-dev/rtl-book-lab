import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge


# listing:test
PERIOD = 255


@cocotb.test()
async def comes_back_after_the_period(dut):
    """The first value comes back after PERIOD clocks and not sooner."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    await ClockCycles(dut.clk, 2, FallingEdge)
    dut.rst.value = 0
    first = int(dut.q.value)
    for clocks in range(1, PERIOD + 1):
        await FallingEdge(dut.clk)
        if int(dut.q.value) == first:
            break
    assert clocks == PERIOD, f"the value {first} came back after {clocks} clocks, expected {PERIOD}"
    assert int(dut.q.value) == first, f"the value {first} did not come back after {PERIOD} clocks"
# end:test
