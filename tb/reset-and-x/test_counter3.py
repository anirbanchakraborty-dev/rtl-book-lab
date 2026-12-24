import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


# listing:test
@cocotb.test()
async def counts_from_zero_after_reset(dut):
    """One edge with reset at 1, then twenty edges of counting, twice over."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)
    for round_ in range(2):
        dut.rst.value = 1
        await FallingEdge(dut.clk)
        for step in range(20):
            count = dut.count.value
            assert count.is_resolvable, f"round {round_}, step {step}: count is {count}"
            assert count == step % 8, f"round {round_}, step {step}: count is {int(count)}, expected {step % 8}"
            dut.rst.value = 0
            await FallingEdge(dut.clk)
# end:test
