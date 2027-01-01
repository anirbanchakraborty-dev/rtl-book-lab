"""The lists of bytes that the fuzzer found, played again on every simulator."""

from pathlib import Path

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge

SPEED, STATUS = 0x04, 0x08
LOST = 1 << 2


async def transfer(dut, write, address, data=0):
    dut.psel.value, dut.pwrite.value = 1, write
    dut.paddr.value, dut.pwdata.value, dut.pstrb.value = address, data, 0xF
    await FallingEdge(dut.clk)
    dut.penable.value = 1
    await FallingEdge(dut.clk)
    while dut.pready.value != 1:
        await FallingEdge(dut.clk)
    answer = dut.prdata.value
    dut.psel.value, dut.penable.value = 0, 0
    return answer


async def play(dut, orders):
    """The same orders as in fuzz_tb.sv. A write at the end of the list has no byte left and sends ff."""
    orders = iter(orders)
    for order in orders:
        address = order & 0b1100
        if order & 0b11 == 0:
            await transfer(dut, 1, address, next(orders, 0xFFFFFFFF))
        elif order & 0b11 == 1:
            await transfer(dut, 0, address)
        else:
            dut.rx.value = order & 1
            await ClockCycles(dut.clk, 8 * ((order >> 2) + 1), rising=False)


# listing:replay
@cocotb.test()
async def a_lost_byte_leaves_its_sign(dut):
    """The list that made the faulty UART lose a byte without a word."""
    text = Path("silent_loss.txt").read_text()
    dut.rst.value, dut.rx.value = 1, 1
    dut.psel.value, dut.penable.value = 0, 0
    Clock(dut.clk, 10, "ns").start()
    await ClockCycles(dut.clk, 3, rising=False)
    dut.rst.value = 0
    await transfer(dut, 1, SPEED, 1)
    await play(dut, bytes.fromhex(text))
    status = int(await transfer(dut, 0, STATUS))
    assert status & LOST, f"STATUS is {status:06x}, and a byte was lost"
# end:replay
