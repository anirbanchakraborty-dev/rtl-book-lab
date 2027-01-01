"""Tests of the transmitter and the receiver, each against a model that has no clock."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ReadOnly, RisingEdge, Timer, ValueChange
from cocotb.utils import get_sim_time
from uart_line import send_frame, watch_line

DIVISOR = 10
BIT = 16 * DIVISOR * 10  # nanoseconds, with a clock period of 10 ns


async def start(dut):
    for name in ("in_valid", "in_data"):
        getattr(dut, name).value = 0
    dut.rx.value = 1
    dut.divisor.value = DIVISOR
    dut.rst.value = 1
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.rst.value = 0


async def collect(dut, received):
    """Append every byte that the receiver hands over, as (byte, error)."""
    while True:
        await RisingEdge(dut.out_valid)
        await ReadOnly()
        received.append((int(dut.out_data.value), int(dut.out_error.value)))


async def transmit(dut, data):
    """Hand one byte to the transmitter."""
    dut.in_valid.value = 1
    dut.in_data.value = data
    while True:
        await ReadOnly()
        ready = int(dut.in_ready.value)
        await RisingEdge(dut.clk)
        if ready:
            break
    dut.in_valid.value = 0


# listing:transmitter
@cocotb.test()
async def transmitter_test(dut):
    """Bytes with and without pauses come out right, and no bit is too short."""
    await start(dut)
    frames, changes = [], []

    async def note_changes():
        while True:
            await ValueChange(dut.tx)
            changes.append(get_sim_time("ns"))

    cocotb.start_soon(watch_line(dut.tx, BIT, frames))
    cocotb.start_soon(note_changes())
    sent = [random.getrandbits(8) for _ in range(40)]
    for byte in sent:
        await transmit(dut, byte)
        if random.random() < 0.3:
            await Timer(random.randrange(15 * BIT) or 1, "ns")
    await Timer(11 * BIT, "ns")
    assert frames == [(byte, 1) for byte in sent]
    assert min(b - a for a, b in zip(changes, changes[1:], strict=False)) >= BIT
    assert not dut.busy.value
# end:transmitter


# listing:loopback
@cocotb.test()
async def loopback_test(dut):
    """The receiver gets back whatever the transmitter sends."""
    await start(dut)
    received = []

    async def wire():
        while True:
            await ValueChange(dut.tx)
            dut.rx.value = dut.tx.value

    cocotb.start_soon(wire())
    cocotb.start_soon(collect(dut, received))
    sent = [random.getrandbits(8) for _ in range(40)]
    for byte in sent:
        await transmit(dut, byte)
    await Timer(11 * BIT, "ns")
    assert received == [(byte, 0) for byte in sent]
# end:loopback


# listing:sweep
async def flaws(dut, percent, count=16):
    """Send frames whose bits are `percent` longer than they should be, and count the wrong ones."""
    received = []
    watcher = cocotb.start_soon(collect(dut, received))
    bit = BIT * (1 + percent / 100)
    sent = [random.getrandbits(8) for _ in range(count)]
    for byte in sent:
        await send_frame(dut.rx, byte, bit)
        dut.rx.value = 1
        if random.random() < 0.3:
            await Timer(random.randrange(1, BIT), "ns")
    await Timer(12 * BIT, "ns")
    watcher.cancel()
    good = [(byte, 0) for byte in sent]
    return count - sum(a == b for a, b in zip(received, good, strict=False))


@cocotb.test()
async def mismatch_test(dut):
    """Bits may be 4.5 percent too long or too short, and 6 percent is too much."""
    await start(dut)
    for half in range(-16, 17):
        percent = half / 2
        wrong = await flaws(dut, percent)
        dut._log.info(f"bits {percent:+.1f} % longer: {wrong} of 16 frames wrong")
        if abs(percent) <= 4.5:
            assert wrong == 0
        if abs(percent) >= 6:
            assert wrong > 0
# end:sweep


# listing:errors
@cocotb.test()
async def framing_test(dut):
    """A frame without a stop bit is reported once, and the next good frame is received."""
    await start(dut)
    received = []
    cocotb.start_soon(collect(dut, received))
    await send_frame(dut.rx, 0xA5, BIT)
    await send_frame(dut.rx, 0x3C, BIT, stop=0)
    await Timer(25 * BIT, "ns")  # the line stays at 0
    dut.rx.value = 1
    await Timer(BIT, "ns")
    await send_frame(dut.rx, 0x5A, BIT)
    assert received == [(0xA5, 0), (0x3C, 1), (0x5A, 0)]


@cocotb.test()
async def glitch_test(dut):
    """A short dip of the line is not a start bit."""
    await start(dut)
    received = []
    cocotb.start_soon(collect(dut, received))
    for length in (5, 100, BIT // 4, BIT * 3 // 8):
        dut.rx.value = 0
        await Timer(length, "ns")
        dut.rx.value = 1
        await Timer(12 * BIT, "ns")
    await send_frame(dut.rx, 0x96, BIT)
    assert received == [(0x96, 0)]
# end:errors
