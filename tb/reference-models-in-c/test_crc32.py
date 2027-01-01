"""The CRC unit against the crc32 function that Python brings along."""

import random
import zlib

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge


# listing:test
@cocotb.test()
async def messages(dut):
    """Random messages with pauses, and the published check value."""
    Clock(dut.clk, 10, "ns").start()
    dut.rst.value = 1
    dut.start.value = dut.in_valid.value = dut.in_byte.value = 0
    await RisingEdge(dut.clk)
    await FallingEdge(dut.clk)
    dut.rst.value = 0
    for message in [b"123456789", b"", *(random.randbytes(random.randrange(1, 40)) for _ in range(60))]:
        early = bool(message) and random.random() < 0.5  # the first byte comes together with start
        dut.start.value = 1
        dut.in_valid.value = 0
        if not early:
            await FallingEdge(dut.clk)
            dut.start.value = 0
        for byte in message:
            dut.in_valid.value = 1
            dut.in_byte.value = byte
            await FallingEdge(dut.clk)
            dut.start.value = dut.in_valid.value = 0
            if random.random() < 0.2:
                await FallingEdge(dut.clk)
        assert int(dut.crc.value) == zlib.crc32(message), message.hex()
# end:test


@cocotb.test()
async def reset(dut):
    """A reset in the middle of a message begins again with an empty one."""
    Clock(dut.clk, 10, "ns").start()
    dut.rst.value = 1
    dut.start.value = 0
    dut.in_valid.value = 1
    dut.in_byte.value = 0x55
    for _ in range(3):
        await FallingEdge(dut.clk)
    assert int(dut.crc.value) == 0
