"""Tests of the UART peripheral from both of its sides."""

import random
import sys
from pathlib import Path

import cocotb
import pyuvm
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / "register-models")]

from register_model import (  # noqa: E402
    RegisterBlock,
    check_bits,
    check_inside,
    check_neighbors,
    check_resets,
)
from uart_agent import SendFrames, UartItem  # noqa: E402
from uart_env import CONTROL, DATA, SPEED, STATUS, UartEnv  # noqa: E402

CLOCK, DIVISOR = 10, 4
BIT = 16 * DIVISOR * CLOCK  # 640 ns
ARRIVED, EMPTY, LOST, BUSY = 1, 2, 4, 8


# listing:base
class UartTest(pyuvm.uvm_test):
    def build_phase(self):
        self.cdb_set("bit", BIT, "env")
        self.env = UartEnv("env", self)

    async def run_phase(self):
        self.raise_objection()
        dut = cocotb.top
        dut.rx.value = 1
        dut.rst.value = 1
        cocotb.start_soon(Clock(dut.clk, CLOCK, "ns").start())
        for _ in range(3):
            await RisingEdge(dut.clk)
        dut.rst.value = 0
        self.bus = self.env.bus.bus
        await self.body(dut)
        self.drop_objection()

    async def send(self, *items):
        """Put frames on the line to the design, and return after the last one."""
        await SendFrames(items).start(self.env.line.sequencer)

    async def wait_for(self, mask, value):
        """Read STATUS until the bits of `mask` are equal to `value`."""
        for _ in range(4000):
            status, _ = await self.bus.read(STATUS)
            if status & mask == value:
                return status
        raise AssertionError(f"STATUS is still {status:06x}")
# end:base


@pyuvm.test()
class RegistersTest(UartTest):
    """The four register tests, for every register except DATA."""

    async def body(self, dut):
        block = RegisterBlock(HERE / "uart.toml", self.bus, dut)
        for check in (check_resets, check_bits, check_neighbors, check_inside):
            await check(block)
        assert not block.faults, block.faults[0]


# listing:send
@pyuvm.test()
class SendTest(UartTest):
    """Bytes go into the queue until it is full, and all of them leave."""

    async def body(self, dut):
        await self.bus.write(SPEED, DIVISOR)
        accepted = 0
        while not await self.bus.write(DATA, random.randrange(256)):
            accepted += 1
        assert accepted in (16, 17), f"{accepted} bytes were accepted"
        status, _ = await self.bus.read(STATUS)
        assert status >> 16 == 16 and status & BUSY, f"STATUS is {status:06x} with a full queue"
        await self.bus.write(DATA, 0x55, strobe=0b1110)  # no strobe for the byte, so nothing to send
        await self.wait_for(EMPTY | BUSY, EMPTY)
# end:send


# listing:receive
@pyuvm.test()
class ReceiveTest(UartTest):
    """Frames with pauses arrive in order, and a missing stop bit is reported with its byte."""

    async def body(self, dut):
        await self.bus.write(SPEED, DIVISOR)
        for _ in range(12):
            stop = int(random.random() < 0.7)
            await self.send(UartItem(random.randrange(256), stop, gap=random.choice((0, 0, 0.3, 2.6))))
            if random.random() < 0.3:
                await self.wait_for(ARRIVED, ARRIVED)
                await self.bus.read(DATA)
        while (await self.bus.read(DATA))[0]:
            pass
# end:receive


# listing:interrupt
@pyuvm.test()
class InterruptTest(UartTest):
    """Each of the three events raises the interrupt if it is enabled, until its cause is gone."""

    async def body(self, dut):
        async def irq_is(value, when):
            await self.bus.settle()
            assert dut.irq.value == value, f"irq is {dut.irq.value} {when}"

        await self.bus.write(SPEED, DIVISOR)
        await irq_is(0, "after the reset")
        await self.bus.write(CONTROL, EMPTY)
        await irq_is(1, "with an empty transmit queue")
        for byte in b"ab":
            await self.bus.write(DATA, byte)
        await irq_is(0, "with a byte in the transmit queue")

        await self.bus.write(CONTROL, ARRIVED)
        await self.send(UartItem(0x31))
        await irq_is(1, "after a byte has arrived")
        await self.bus.read(DATA)
        await irq_is(0, "after the byte was read")

        await self.bus.write(CONTROL, LOST)
        await self.send(*[UartItem(random.randrange(256)) for _ in range(16)])
        await irq_is(0, "with a full receive queue")
        await self.send(UartItem(0x32))
        await irq_is(1, "after a byte was lost")
        await self.bus.write(STATUS, 0)
        await irq_is(1, "after a write of 0 to STATUS")
        await self.bus.write(STATUS, LOST)
        await irq_is(0, "after a write of 1 to the bit")
        while (await self.bus.read(DATA))[0]:
            pass
# end:interrupt


# listing:both
@pyuvm.test()
class BothWaysTest(UartTest):
    """The line is busy in both directions, and the program reads too late."""

    async def body(self, dut):
        await self.bus.write(SPEED, DIVISOR)
        for _ in range(16):
            await self.bus.write(DATA, random.randrange(256))
        frames = [UartItem(random.randrange(256), stop=int(n != 5)) for n in range(18)]
        arriving = cocotb.start_soon(self.send(*frames))
        for _ in range(8):  # keeps the transmitter at work until the last frame has arrived
            await Timer(20 * BIT, "ns")
            await self.bus.write(DATA, random.randrange(256))
        await arriving
        status, _ = await self.bus.read(STATUS)
        assert status >> 8 & 31 == 16 and status & LOST, f"STATUS is {status:06x} after 18 frames"
        while (await self.bus.read(DATA))[0]:
            pass
        await self.wait_for(EMPTY | BUSY, EMPTY)
# end:both
