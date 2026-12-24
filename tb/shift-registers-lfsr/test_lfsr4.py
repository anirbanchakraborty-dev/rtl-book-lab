import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge


# listing:test
@cocotb.test()
async def visits_fifteen_values(dut):
    """From reset, every value but 0 comes once, and the loop then starts again."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    await ClockCycles(dut.clk, 2, FallingEdge)
    dut.rst.value = 0
    values = []
    for _ in range(30):
        values.append(int(dut.q.value))
        await FallingEdge(dut.clk)
    assert sorted(values[:15]) == list(range(1, 16)), f"the first 15 values are {values[:15]}"
    assert values[15:] == values[:15], f"the next 15 values are {values[15:]}"
# end:test
