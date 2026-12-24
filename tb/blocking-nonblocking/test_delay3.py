import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


# listing:test
@cocotb.test()
async def takes_three_edges(dut):
    """The numbers 1, 2, 3 and so on go in, one for each edge, and come out two behind."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    await FallingEdge(dut.clk)
    for n in range(1, 201):
        dut.d.value = n
        await FallingEdge(dut.clk)
        if n > 2:
            assert dut.q.value.is_resolvable, f"after edge {n}: q is {dut.q.value}"
            assert dut.q.value == n - 2, f"after edge {n}: q is {int(dut.q.value)}, expected {n - 2}"
# end:test
