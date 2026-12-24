import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


# listing:test
@cocotb.test()
async def ticks_once_in_ten_clocks(dut):
    """Two ticks are ten clocks apart, and each lasts for one clock."""
    dut.rst.value = 1
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    ticks = []
    for clock in range(100):
        await FallingEdge(dut.clk)
        if dut.tick.value == 1:
            ticks.append(clock)
    gaps = [later - earlier for earlier, later in zip(ticks, ticks[1:])]
    assert gaps == [10] * 9, f"the ticks are {gaps} clocks apart"
# end:test
