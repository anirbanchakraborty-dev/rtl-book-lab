"""The FIFO under a UVM testbench written in Python, with the four tests of the SystemVerilog one."""

import random
from collections import Counter, deque

import cocotb
import pyuvm
from cocotb.clock import Clock
from cocotb.triggers import Combine, FallingEdge, RisingEdge
from pyuvm import ConfigDB, uvm_factory

DEPTH = 8
WORDS = 200


# listing:items
class PacedItem(pyuvm.uvm_sequence_item):
    """A word, and the idle cycles before it is offered or taken."""

    def randomize(self):
        self.data = random.randrange(256)
        shortest, longest = random.choices([(0, 0), (1, 3), (4, 12)], weights=(3, 2, 1))[0]
        self.gap = random.randint(shortest, longest)


class EagerItem(PacedItem):
    def randomize(self):
        super().randomize()
        self.gap = 0


class SlowItem(PacedItem):
    def randomize(self):
        super().randomize()
        self.gap = random.randint(4, 12)


class PacedSequence(pyuvm.uvm_sequence):
    async def body(self):
        for _ in range(WORDS):
            item = uvm_factory().create_object_by_type(PacedItem, self.sequencer.get_full_name(), "item")
            await self.start_item(item)
            item.randomize()
            await self.finish_item(item)
# end:items


# listing:drivers
class LinkDriver(pyuvm.uvm_driver):
    """Takes items from the sequencer. A subclass knows the pins."""

    def build_phase(self):
        self.dut = ConfigDB().get(self, "", "DUT")

    async def run_phase(self):
        await FallingEdge(self.dut.rst)
        while True:
            item = await self.seq_item_port.get_next_item()
            for _ in range(item.gap):
                await FallingEdge(self.dut.clk)
            await self.send(item)
            self.seq_item_port.item_done()

    async def until(self, signal):
        """Waits for a clock edge at which the other side agrees, and then for the falling edge."""
        await RisingEdge(self.dut.clk)
        while signal.value != 1:
            await RisingEdge(self.dut.clk)
        await FallingEdge(self.dut.clk)


class WordDriver(LinkDriver):
    async def send(self, item):
        self.dut.in_valid.value = 1
        self.dut.in_data.value = item.data
        await self.until(self.dut.in_ready)
        self.dut.in_valid.value = 0


class PauseDriver(LinkDriver):
    async def send(self, item):
        self.dut.out_ready.value = 1
        await self.until(self.dut.out_valid)
        self.dut.out_ready.value = 0
# end:drivers


# listing:monitor
class LinkMonitor(pyuvm.uvm_monitor):
    """Announces each word that is handed over on one side, "in" or "out"."""

    side = "in"  # set by the parent

    def build_phase(self):
        self.seen = pyuvm.uvm_analysis_port("seen", self)
        self.dut = ConfigDB().get(self, "", "DUT")

    async def run_phase(self):
        valid, ready, data = (getattr(self.dut, f"{self.side}_{name}") for name in ("valid", "ready", "data"))
        while True:
            await RisingEdge(self.dut.clk)
            if self.dut.rst.value == 0 and valid.value == 1 and ready.value == 1:
                self.seen.write(int(data.value))


class LinkAgent(pyuvm.uvm_agent):
    side, driver_type = "in", WordDriver  # set by the parent

    def build_phase(self):
        self.sequencer = pyuvm.uvm_sequencer("sequencer", self)
        self.driver = self.driver_type.create("driver", self)
        self.monitor = LinkMonitor.create("monitor", self)
        self.monitor.side = self.side

    def connect_phase(self):
        self.driver.seq_item_port.connect(self.sequencer.seq_item_export)
# end:monitor


# listing:comparer
class WentIn(pyuvm.uvm_subscriber):
    def write(self, word):
        self.get_parent().inside_now.append(word)


class CameOut(pyuvm.uvm_subscriber):
    def write(self, word):
        self.get_parent().compare(word)


class Comparer(pyuvm.uvm_scoreboard):
    def build_phase(self):
        self.went_in = WentIn("went_in", self)
        self.came_out = CameOut("came_out", self)
        self.inside_now = deque()
        self.compared = 0

    def compare(self, word):
        assert self.inside_now, f"{word:02x} came out of an empty FIFO"
        expected = self.inside_now.popleft()
        assert word == expected, f"{word:02x} came out, expected {expected:02x}"
        self.compared += 1

    def check_phase(self):
        assert self.compared == WORDS, f"{self.compared} words were compared, not {WORDS}"
        assert not self.inside_now, f"{len(self.inside_now)} words went in and never came out"
# end:comparer


# listing:level
class LevelWatch(pyuvm.uvm_component):
    """Predicts valid and ready from the number of words inside, and counts what happened at which level."""

    def build_phase(self):
        self.dut = ConfigDB().get(self, "", "DUT")
        self.moves = Counter()

    async def run_phase(self):
        dut, level, quiet = self.dut, 0, 0
        await FallingEdge(dut.rst)
        while True:
            await RisingEdge(dut.clk)
            assert dut.in_ready.value == (level < DEPTH), f"in_ready is {dut.in_ready.value} with {level} words inside"
            assert dut.out_valid.value == (level > 0), f"out_valid is {dut.out_valid.value} with {level} words inside"
            enters = int(dut.in_valid.value == 1 and dut.in_ready.value == 1)
            leaves = int(dut.out_valid.value == 1 and dut.out_ready.value == 1)
            self.moves["empty" if level == 0 else "full" if level == DEPTH else "some", enters, leaves] += 1
            level += enters - leaves
            quiet = 0 if enters or leaves else quiet + 1
            assert quiet < 100, "no word has moved for 100 cycles"

    def report_phase(self):
        self.logger.info(f"{len(self.moves)} of the 8 possible moves, {self.moves.total()} cycles")
# end:level


# listing:env
class FifoEnv(pyuvm.uvm_env):
    def build_phase(self):
        self.before_it = LinkAgent.create("before_it", self)
        self.after_it = LinkAgent.create("after_it", self)
        self.after_it.side, self.after_it.driver_type = "out", PauseDriver
        self.compares = Comparer.create("compares", self)
        self.levels = LevelWatch.create("levels", self)

    def connect_phase(self):
        self.before_it.monitor.seen.connect(self.compares.went_in.analysis_export)
        self.after_it.monitor.seen.connect(self.compares.came_out.analysis_export)
# end:env


# listing:tests
@pyuvm.test()
class RandomTest(pyuvm.uvm_test):
    before_it = after_it = PacedItem

    def build_phase(self):
        self.dut = cocotb.top
        ConfigDB().set(None, "*", "DUT", self.dut)
        for side in ("before_it", "after_it"):
            wanted = getattr(self, side)
            if wanted is not PacedItem:
                path = f"uvm_test_top.env.{side}.sequencer.item"
                uvm_factory().set_inst_override_by_type(PacedItem, wanted, path)
        self.env = FifoEnv.create("env", self)

    async def run_phase(self):
        self.raise_objection()
        self.dut.in_valid.value = 0
        self.dut.out_ready.value = 0
        self.dut.rst.value = 1
        Clock(self.dut.clk, 10, unit="ns").start()
        for _ in range(2):
            await FallingEdge(self.dut.clk)
        self.dut.rst.value = 0
        words = cocotb.start_soon(PacedSequence("words").start(self.env.before_it.sequencer))
        pauses = cocotb.start_soon(PacedSequence("pauses").start(self.env.after_it.sequencer))
        await Combine(words, pauses)
        for _ in range(5):
            await FallingEdge(self.dut.clk)
        self.drop_objection()


@pyuvm.test()
class StreamTest(RandomTest):
    before_it = after_it = EagerItem


@pyuvm.test()
class FillTest(RandomTest):
    before_it, after_it = EagerItem, SlowItem


@pyuvm.test()
class DrainTest(RandomTest):
    before_it, after_it = SlowItem, EagerItem
# end:tests
