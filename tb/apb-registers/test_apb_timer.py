"""The APB timer under a small UVM testbench in Python."""

import random

import cocotb
import pyuvm
from apb_agent import ApbAgent, ApbItem
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge
from cocotb.utils import get_sim_time

CONTROL, PERIOD, COUNT, STATUS, IDENT = 0x00, 0x04, 0x08, 0x0C, 0x10
REGISTERS = (CONTROL, PERIOD, COUNT, STATUS, IDENT)
READ_ONLY = (COUNT, IDENT)


# listing:model
class TimerModel:
    """What the timer holds in the present cycle."""

    def __init__(self):
        self.control, self.period, self.count, self.expired = 0, 0xFFFF, 0xFFFF, 0

    def irq(self):
        return self.control >> 1 & self.expired

    def refuses(self, write, address):
        return address not in REGISTERS or (write and address in READ_ONLY)

    def read(self, address):
        values = (self.control, self.period, self.count, self.expired, 0x54494D31)
        return dict(zip(REGISTERS, values)).get(address, 0)

    def step(self, write=None):
        """Go to the next cycle. `write` is the transfer that acts in this one, or None."""
        enable = self.control & 1
        expire = enable and self.count == 0
        self.count = self.count - 1 if enable and not expire else self.period
        if write:
            mask = sum(0xFF << 8 * i for i in range(4) if write.strobe >> i & 1)
            if write.address == CONTROL and mask & 1:
                self.control = write.data & 3
            if write.address == PERIOD:
                self.period = (self.period & ~mask | write.data & mask) & 0xFFFF
            if write.address == STATUS and write.data & mask & 1:
                self.expired = 0
        if expire:
            self.expired = 1
# end:model


# listing:scoreboard
class TimerScoreboard(pyuvm.uvm_subscriber):
    """Steps the model with the clock, and compares the interrupt and every transfer with it."""

    def build_phase(self):
        self.model, self.expected, self.finished, self.compared = TimerModel(), None, [], 0

    async def run_phase(self):
        dut = cocotb.top
        await FallingEdge(dut.rst)
        setup = False
        while True:
            await FallingEdge(dut.clk)
            assert dut.irq.value == self.model.irq(), f"irq is {dut.irq.value}, expected {self.model.irq()}"
            acting = None
            if dut.psel.value == 1 and dut.penable.value == 1:
                write, address = dut.pwrite.value == 1, int(dut.paddr.value)
                if write and not self.model.refuses(write, address):
                    acting = ApbItem(True, address, int(dut.pwdata.value), int(dut.pstrb.value))
                elif not write and setup:  # the first cycle of the access phase
                    self.expected = self.model.read(address)
            if self.finished:
                self.compare(self.finished.pop())
            setup = dut.psel.value == 1 and dut.penable.value == 0
            self.model.step(acting)

    def write(self, item):
        self.finished.append(item)  # compared by the loop, after it has noted what to expect

    def compare(self, item):
        refused = self.model.refuses(item.write, item.address)
        assert item.error == refused, f"{item}: error is {item.error}, expected {refused}"
        if not item.write:
            assert item.data == self.expected, f"{item}: expected {self.expected:08x}"
        self.compared += 1
# end:scoreboard


class EachRegister(pyuvm.uvm_sequence):
    """Read every register once."""

    async def body(self):
        for address in REGISTERS:
            await self.send(ApbItem(False, address))

    async def send(self, item):
        await self.start_item(item)
        await self.finish_item(item)
        return item


class RefusedWrites(EachRegister):
    """A write to each of five addresses that take none, and every register read after each."""

    async def body(self):
        for address in (COUNT, IDENT, 0x14, 0x01, 0xFC):
            await self.send(ApbItem(True, address, 0xFFFF_FFFF))
            await super().body()


# listing:random
class RandomTransfers(EachRegister):
    """Reads and writes at random, mostly with short periods so that the timer expires often."""

    async def body(self):
        await self.send(ApbItem(True, PERIOD, 5))
        for _ in range(500):
            address = random.choice(REGISTERS) if random.random() < 0.9 else random.randrange(256)
            data = random.getrandbits(32)
            if address == PERIOD and random.random() < 0.9:
                data &= 0xFFFF_0007
            if address == CONTROL and random.random() < 0.8:
                data |= 1
            strobe = random.choice((0xF, random.randrange(16)))
            gap = random.choice((0, 0, 1, 3))
            await self.send(ApbItem(random.random() < 0.6, address, data, strobe, gap))
# end:random


class TimerTest(pyuvm.uvm_test):
    """Reset, one sequence, and a count of what was compared."""

    sequence = EachRegister

    def build_phase(self):
        self.agent = ApbAgent("agent", self)
        self.scoreboard = TimerScoreboard("scoreboard", self)

    def connect_phase(self):
        self.agent.monitor.ap.connect(self.scoreboard.analysis_export)

    async def run_phase(self):
        self.raise_objection()
        dut = cocotb.top
        for name in ("psel", "penable", "pwrite", "paddr", "pwdata", "pstrb"):
            getattr(dut, name).value = 0
        dut.rst.value = 1
        cocotb.start_soon(Clock(dut.clk, 10, "ns").start())
        for _ in range(3):
            await RisingEdge(dut.clk)
        dut.rst.value = 0
        await self.stimulus()
        for _ in range(2):
            await FallingEdge(dut.clk)
        self.drop_objection()

    async def stimulus(self):
        await self.sequence("transfers").start(self.agent.sequencer)

    def check_phase(self):
        assert self.scoreboard.compared > 0, "no transfer was compared"
        cocotb.log.info("compared %d transfers", self.scoreboard.compared)


@pyuvm.test()
class ResetValuesTest(TimerTest):
    """After reset every register holds the value of the map."""


@pyuvm.test()
class RefusedWritesTest(TimerTest):
    """A refused write gives an error and changes nothing."""

    sequence = RefusedWrites


@pyuvm.test()
class RandomTest(TimerTest):
    """500 transfers at random addresses while the timer runs."""

    sequence = RandomTransfers


@pyuvm.test()
class InterruptTest(TimerTest):
    """A program starts the timer and answers its interrupts."""

    # listing:program
    async def stimulus(self):
        dut, program, rises = cocotb.top, EachRegister("program"), []
        program.sequencer = self.agent.sequencer
        await program.send(ApbItem(True, PERIOD, 9))
        await program.send(ApbItem(True, CONTROL, 3))
        for _ in range(3):
            await RisingEdge(dut.irq)
            rises.append(round(get_sim_time("ns")))
            status = await program.send(ApbItem(False, STATUS))
            assert status.data == 1, f"STATUS is {status.data} during the interrupt"
            await program.send(ApbItem(True, STATUS, 1))
            await FallingEdge(dut.clk)
            assert dut.irq.value == 0, "the interrupt stays after the flag was cleared"
        gaps = [later - earlier for earlier, later in zip(rises, rises[1:])]
        assert gaps == [100, 100], f"the interrupts are {gaps} ns apart"
    # end:program
