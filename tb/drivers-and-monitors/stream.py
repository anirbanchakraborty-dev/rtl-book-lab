"""Words as transactions, and the drivers and monitors that turn them into signals and back."""

from dataclasses import dataclass, field

from cocotb.queue import Queue
from cocotb.triggers import FallingEdge, ReadOnly
from cocotb.utils import get_sim_time


# listing:word
@dataclass(frozen=True)
class Word:
    """One word that crosses a stream. The time is a note for the reader and isn't compared."""

    source: int
    data: int
    time: int = field(default=0, compare=False)

    def __str__(self):
        return f"word {self.data:02x} of input {self.source} at {self.time} ns"
    # end:word


def now():
    """The simulated time in whole nanoseconds."""
    return round(get_sim_time("ns"))


# listing:input
class InputPort:
    """The three signals of one input, cut out of the wide ports of the arbiter."""

    def __init__(self, pins, source):
        self.pins = pins
        self.source = source
        self.name = f"input {source}"

    def offer(self, word):
        self.pins.offers[self.source] = word.data
        self.pins.drive()

    def withdraw(self):
        self.pins.offers.pop(self.source, None)
        self.pins.drive()

    def valid(self):
        return self.pins.dut.in_valid.value[self.source] == 1

    def ready(self):
        return self.pins.dut.in_ready.value[self.source] == 1

    def word(self):
        width = self.pins.width
        data = self.pins.dut.in_data.value.to_unsigned() >> self.source * width
        return Word(self.source, data % 2**width, now())
    # end:input


class InputPins:
    """The inputs share three wide ports, and a simulator writes a port as a whole."""

    def __init__(self, dut):
        self.dut = dut
        self.width = len(dut.out_data)
        self.offers = {}
        self.drive()

    def drive(self):
        self.dut.in_valid.value = sum(1 << i for i in self.offers)
        self.dut.in_data.value = sum(data << i * self.width for i, data in self.offers.items())


class OutputPort:
    """The signals of the output, under the names that a monitor uses."""

    name = "output"

    def __init__(self, dut):
        self.dut = dut

    def valid(self):
        return self.dut.out_valid.value == 1

    def ready(self):
        return self.dut.out_ready.value == 1

    def word(self):
        source = self.dut.out_source.value.to_unsigned()
        return Word(source, self.dut.out_data.value.to_unsigned(), now())


# listing:driver
class SourceDriver:
    """Takes words from a queue and offers each of them until it has moved."""

    def __init__(self, clk, port, pause):
        self.clk = clk
        self.port = port
        self.pause = pause
        self.todo = Queue()

    async def run(self):
        while True:
            word = await self.todo.get()
            for _ in range(self.pause()):
                await FallingEdge(self.clk)
            self.port.offer(word)
            moved = False
            while not moved:
                await ReadOnly()
                moved = self.port.ready()
                await FallingEdge(self.clk)
            self.port.withdraw()
    # end:driver


# listing:sink
class SinkDriver:
    """Decides on every clock whether the sink is ready."""

    def __init__(self, clk, ready, wish):
        self.clk = clk
        self.ready = ready
        self.wish = wish

    async def run(self):
        while True:
            self.ready.value = self.wish()
            await FallingEdge(self.clk)
    # end:sink


# listing:monitor
class Monitor:
    """Watches one stream, checks its rules and turns every transfer into a word."""

    def __init__(self, clk, port):
        self.clk = clk
        self.port = port
        self.found = Queue()

    async def run(self):
        waiting = None
        while True:
            await ReadOnly()
            word = self.port.word() if self.port.valid() else None
            if waiting is not None:
                assert word is not None, f"{self.port.name}: {waiting} was withdrawn"
                assert word == waiting, f"{self.port.name}: {waiting}, then {word}"
            if word is not None and self.port.ready():
                self.found.put_nowait(word)
                waiting = None
            else:
                waiting = word
            await FallingEdge(self.clk)
    # end:monitor
