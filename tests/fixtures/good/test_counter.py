import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


@cocotb.test()
async def counts_only_when_enabled(dut):
    Clock(dut.clk, 10, unit="ns").start()
    dut.rst.value = 1
    dut.en.value = 0
    # The clock's first edge leaves 'U', which VHDL's rising_edge does not count.
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    expected = 0
    for enable in (1, 1, 0, 1, 0, 0, 1, 1):
        dut.en.value = enable
        await FallingEdge(dut.clk)
        expected = (expected + enable) % 4
        assert int(dut.count.value) == expected
