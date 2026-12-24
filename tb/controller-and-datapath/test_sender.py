import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge


async def reset(dut):
    """Start the clock and hold the reset for two clocks, with every input at 0."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.rst.value = 1
    dut.start.value, dut.data.value = 0, 0
    await FallingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0


# listing:test
async def receive(dut):
    """The byte on sout in the next eight clocks, highest bit first."""
    byte = 0
    for bit in range(8):
        await FallingEdge(dut.clk)
        assert dut.busy.value == 1, f"bit {bit}: busy is {dut.busy.value}"
        byte = 2 * byte + int(dut.sout.value)
    return byte


@cocotb.test()
async def sends_every_byte_of_a_message(dut):
    """Bytes sent one after another arrive whole, with one clock between them."""
    await reset(dut)
    message = [0x01, 0x80, 0xFF, 0x00] + [random.randrange(256) for _ in range(40)]
    dut.start.value = 1
    for number, byte in enumerate(message):
        dut.data.value = byte
        await FallingEdge(dut.clk)
        assert dut.busy.value == 1, f"byte {number}: busy is {dut.busy.value} in the loading clock"
        dut.start.value = number < len(message) - 1
        got = await receive(dut)
        assert got == byte, f"byte {number}: sent {byte:08b} and received {got:08b}"
    await FallingEdge(dut.clk)
    assert dut.busy.value == 0, f"after the message busy is {dut.busy.value}"
# end:test


@cocotb.test()
async def sends_one_byte_after_a_wait(dut):
    """A sender that has waited takes one byte, sends it and waits again."""
    await reset(dut)
    for wait in range(12):
        for _ in range(wait):
            await FallingEdge(dut.clk)
            assert dut.busy.value == 0, f"waiting: busy is {dut.busy.value}"
        byte = random.randrange(256)
        dut.start.value, dut.data.value = 1, byte
        await FallingEdge(dut.clk)
        dut.start.value = 0
        got = await receive(dut)
        assert got == byte, f"after a wait of {wait}: sent {byte:08b} and received {got:08b}"
        await FallingEdge(dut.clk)
        assert dut.busy.value == 0, f"after the byte busy is {dut.busy.value}"
