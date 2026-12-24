import random
import struct

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, with_timeout

ECHO_REPLY, UNREACHABLE, REDIRECT, ECHO_REQUEST = 0, 3, 5, 8


# listing:message
def ones_sum(message):
    """Add the 16-bit words of a message, and add every carry back in at the right."""
    total = sum(struct.unpack(f">{len(message) // 2}H", message))
    while total > 0xFFFF:
        total = (total & 0xFFFF) + (total >> 16)
    return total


def echo(kind, identifier, sequence_number, data, code=0):
    """The eight bytes of the header, with the checksum of the header and its data."""
    fields = struct.pack(">HH", identifier, sequence_number)
    checksum = 0xFFFF - ones_sum(struct.pack(">BBH", kind, code, 0) + fields + data)
    return struct.pack(">BBH", kind, code, checksum) + fields


# end:message


class Host:
    """Sends bytes to the design and keeps the bytes that come back."""

    def __init__(self, dut, rng, busy_in, busy_out):
        self.dut = dut
        self.rng = rng
        self.busy_in = busy_in
        self.busy_out = busy_out
        self.answer = b""

    async def reset(self):
        dut = self.dut
        cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
        dut.rst.value = 1
        dut.in_valid.value = 0
        dut.in_byte.value = 0
        dut.out_ready.value = 0
        await FallingEdge(dut.clk)
        await FallingEdge(dut.clk)
        dut.rst.value = 0
        cocotb.start_soon(self.watch())
        cocotb.start_soon(self.read())

    async def watch(self):
        dut = self.dut
        while True:
            await RisingEdge(dut.clk)
            if dut.out_valid.value and dut.out_ready.value:
                self.answer += bytes([int(dut.out_byte.value)])

    async def read(self):
        while True:
            self.dut.out_ready.value = int(self.rng.random() < self.busy_out)
            await FallingEdge(self.dut.clk)

    async def send(self, message):
        dut = self.dut
        for byte in message:
            while self.rng.random() >= self.busy_in:
                await FallingEdge(dut.clk)
            dut.in_valid.value = 1
            dut.in_byte.value = byte
            await RisingEdge(dut.clk)
            while not dut.in_ready.value:
                await RisingEdge(dut.clk)
            await FallingEdge(dut.clk)
            dut.in_valid.value = 0

    async def quiet(self):
        """Wait long enough for the last answer."""
        for _ in range(round(30 / self.busy_out)):
            await FallingEdge(self.dut.clk)


async def start(dut, busy_in=1.0, busy_out=1.0):
    host = Host(dut, random.Random(2026), busy_in, busy_out)
    await host.reset()
    return host


# listing:tests
@cocotb.test()
async def a_ping_is_answered(dut):
    host = await start(dut)
    data = b"hello!"
    await host.send(echo(ECHO_REQUEST, 0x1234, 7, data))
    await host.quiet()
    assert host.answer == echo(ECHO_REPLY, 0x1234, 7, data)
    assert dut.last_ping.value == 7


@cocotb.test()
async def the_checksum_keeps_its_carry(dut):
    host = await start(dut)
    for data, before, after in (
        (b"\x00\xfe", b"\xf7\x00", b"\xff\x00"),
        (b"\xf8\x00", b"\xff\xfd", b"\x07\xfe"),
    ):
        request = echo(ECHO_REQUEST, 0, 1, data)
        reply = echo(ECHO_REPLY, 0, 1, data)
        assert (request[2:4], reply[2:4]) == (before, after)
        host.answer = b""
        await host.send(request)
        await host.quiet()
        assert host.answer == reply


@cocotb.test()
async def other_messages_get_no_answer(dut):
    host = await start(dut)
    assert dut.gateway.value == 0
    await host.send(echo(ECHO_REPLY, 1, 2, b""))
    await host.send(echo(UNREACHABLE, 3, 4, b""))
    await host.send(echo(ECHO_REQUEST, 5, 6, b"", code=1))
    await host.send(struct.pack(">BBH4B", REDIRECT, 1, 0, 192, 0, 2, 1))
    await host.quiet()
    assert host.answer == b""
    assert dut.last_ping.value == 0
    assert dut.gateway.value == 0xC0000201


@cocotb.test()
async def many_messages_with_pauses(dut):
    host = await start(dut, busy_in=0.7, busy_out=0.6)
    rng = random.Random(7)
    expected = b""

    async def send_all():
        nonlocal expected
        for _ in range(200):
            kind = rng.choice((ECHO_REPLY, UNREACHABLE, REDIRECT, ECHO_REQUEST, ECHO_REQUEST))
            fields = (rng.getrandbits(16), rng.getrandbits(16), rng.randbytes(8))
            if kind == ECHO_REQUEST:
                expected += echo(ECHO_REPLY, *fields)
            await host.send(echo(kind, *fields))
        await host.quiet()

    await with_timeout(send_all(), 200, "us")
    assert host.answer == expected


# end:tests
