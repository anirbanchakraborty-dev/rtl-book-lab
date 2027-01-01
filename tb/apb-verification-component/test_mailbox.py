"""The second user of the package: a mailbox with two buses."""

import random
import sys
from collections import deque
from pathlib import Path

import cocotb
import pyuvm
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge, gather

sys.path.insert(0, str(Path(__file__).resolve().parent))

from apb_vc import ApbAgent, ApbChecker, ApbConfig, ApbItem  # noqa: E402

WORD, STATUS, DEPTH = 0x0, 0x4, 8
OTHER = {"a": "b", "b": "a"}


# listing:scoreboard
class Listener(pyuvm.uvm_subscriber):
    """Passes each transfer on, with the name of its bus."""

    def write(self, item):
        self.board.cycle.append((self.side, item))


class MailboxScoreboard(pyuvm.uvm_component):
    def build_phase(self):
        self.cycle, self.compared = [], 0
        self.waiting = {"a": deque(), "b": deque()}  # the words that wait for each side

    async def run_phase(self):
        while True:
            await RisingEdge(cocotb.top.clk)
            transfers, self.cycle = self.cycle, []
            for side, item in transfers:  # all are judged by the state before this cycle
                self.judge(side, item)
            for side, item in transfers:
                if item.address == WORD and not item.error:
                    if item.write:
                        self.waiting[OTHER[side]].append(item.data)
                    else:
                        self.waiting[side].popleft()

    def judge(self, side, item):
        mine, theirs = self.waiting[side], self.waiting[OTHER[side]]
        room = len(theirs) < DEPTH
        if item.write:
            refused, data = item.address != WORD or not room, item.data
        elif item.address == STATUS:
            refused, data = False, 2 * room + bool(mine)
        else:
            refused = item.address != WORD or not mine
            data = 0 if refused else mine[0]
        assert item.error == refused, f"{side}: {item}: error is {item.error}, expected {refused}"
        assert item.data == data, f"{side}: {item}: expected {data:x}"
        self.compared += 1
# end:scoreboard


class MailboxTest(pyuvm.uvm_test):
    """Two agents, one for each bus."""

    # listing:env
    settings = {"a": {}, "b": {}}

    def build_phase(self):
        self.agents, self.listeners = {}, {}
        self.board = MailboxScoreboard("board", self)
        for side in "ab":
            config = ApbConfig(cocotb.top, prefix=f"{side}_", limit=0, **self.settings[side])
            self.cdb_set("config", config, f"agent_{side}")
            self.agents[side] = ApbAgent(f"agent_{side}", self)
            self.listeners[side] = Listener(f"listener_{side}", self)
            self.listeners[side].side, self.listeners[side].board = side, self.board

    def connect_phase(self):
        for side in "ab":
            self.agents[side].ap.connect(self.listeners[side].analysis_export)
    # end:env

    async def run_phase(self):
        self.raise_objection()
        dut = cocotb.top
        for side in "ab":
            self.agents[side].config.idle()
        dut.rst.value = 1
        cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
        for _ in range(3):
            await RisingEdge(dut.clk)
        dut.rst.value = 0
        await self.stimulus()
        for _ in range(3):
            await RisingEdge(dut.clk)
        self.drop_objection()


@pyuvm.test()
class LetterTest(MailboxTest):
    """One word in each direction."""

    async def stimulus(self):
        a, b = self.agents["a"].bus, self.agents["b"].bus
        assert await b.read(STATUS) == (2, False), "the box is not empty after the reset"
        await a.write(WORD, 0x1234)
        await a.settle()
        assert await b.read(STATUS) == (3, False), "the word did not arrive"
        assert await b.read(WORD) == (0x1234, False)
        await b.write(WORD, 0xBEEF)
        await b.settle()
        assert await a.read(WORD) == (0xBEEF, False)


@pyuvm.test()
class RandomTest(MailboxTest):
    """Both sides at once. Each side writes for a while and then reads for a while."""

    # listing:random
    async def program(self, side):
        rng, bus = random.Random(f"{side}{cocotb.RANDOM_SEED}"), self.agents[side].bus
        for _ in range(20):
            writes = rng.choice((0.1, 0.5, 0.9))
            for _ in range(25):
                address = rng.choices((WORD, STATUS, rng.randrange(16)), (8, 1, 1))[0]
                item = ApbItem(rng.random() < writes, address, rng.randrange(2**16), gap=rng.choice((0, 0, 1, 4)))
                item.data = item.data if item.write else 0
                await bus.send(item)

    async def stimulus(self):
        await gather(self.program("a"), self.program("b"))
    # end:random

    def check_phase(self):
        for agent in self.agents.values():
            assert not agent.coverage.missing(), f"{agent.get_name()} never saw: {agent.coverage.missing()}"
        self.logger.info(f"{self.board.compared} transfers compared")


# listing:recorder
class Recorder(ApbChecker):
    """Notes a broken rule instead of ending the test."""

    def build_phase(self):
        self.notes = []

    def broken(self, text):
        self.notes.append(text)
# end:recorder


# listing:waves
QUIET = dict(psel=0, penable=0, pwrite=0, paddr=STATUS, pwdata=0)
SETUP = dict(QUIET, psel=1)
ACCESS = dict(SETUP, penable=1)
WAVES = [
    ([QUIET, SETUP, ACCESS, QUIET], None),
    ([QUIET, SETUP, QUIET, QUIET], "psel falls before the end of the transfer"),
    ([QUIET, ACCESS, QUIET, QUIET], "penable is high in the setup phase"),
    ([QUIET, SETUP, SETUP, ACCESS], "penable is low in the access phase"),
    ([QUIET, SETUP, dict(ACCESS, paddr=WORD), QUIET], "the request changes during the transfer"),
    ([QUIET, dict(SETUP, pwrite=1), dict(ACCESS, pwrite=1, pwdata=5), QUIET],
     "the written data change during the transfer"),
]
# end:waves


@pyuvm.test()
class RulesTest(MailboxTest):
    """Breaks the rules of the requester one at a time, and looks whether the checker notices."""

    settings = {"a": {}, "b": {"active": False}}

    def build_phase(self):
        pyuvm.uvm_factory().set_type_override_by_type(ApbChecker, Recorder)
        super().build_phase()

    # listing:rules
    async def stimulus(self):
        bus, checker = self.agents["b"].config, self.agents["b"].checker
        for cycles, expected in WAVES:
            checker.notes.clear()
            for cycle in cycles:
                for name, value in cycle.items():
                    bus.drive(name, value)
                await RisingEdge(bus.clk)
            bus.idle()
            await FallingEdge(bus.clk)
            wanted = [expected] if expected else []
            assert checker.notes == wanted, f"expected {wanted}, the checker says {checker.notes}"
            await RisingEdge(bus.clk)
    # end:rules
