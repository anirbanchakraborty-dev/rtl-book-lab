"""The bus and the line of the UART, for both tests of this chapter."""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, ReadOnly


async def transfer(dut, write, address, data):
    """One transfer on the APB bus. Gives back what the UART answers."""
    dut.psel.value = 1
    dut.penable.value = 0
    dut.pwrite.value = write
    dut.paddr.value = address
    dut.pwdata.value = data
    dut.pstrb.value = 0xF if write else 0
    await FallingEdge(dut.clk)
    dut.penable.value = 1
    await ReadOnly()
    while dut.pready.value != 1:
        await FallingEdge(dut.clk)
        await ReadOnly()
    answer = 0 if write else int(dut.prdata.value)
    await FallingEdge(dut.clk)
    dut.psel.value = 0
    dut.penable.value = 0
    return answer


async def loop_back(dut):
    """Tie the line that leaves the UART to the line that enters it."""
    while True:
        dut.rx.value = int(dut.tx.value)
        await FallingEdge(dut.clk)


async def start(dut):
    """Reset the UART, start its clock and tie its line back to itself."""
    dut.rst.value = 1
    dut.psel.value = 0
    dut.penable.value = 0
    dut.rx.value = 1
    cocotb.start_soon(Clock(dut.clk, 10, "ns").start())
    for _ in range(2):
        await FallingEdge(dut.clk)
    dut.rst.value = 0
    cocotb.start_soon(loop_back(dut))
