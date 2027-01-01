"""An agent for AXI4-Lite: one task for each channel, and a monitor that checks the rules."""

import random
from collections import deque

import cocotb
import pyuvm
from cocotb.queue import Queue
from cocotb.triggers import Event, FallingEdge, RisingEdge

OKAY, SLVERR = 0, 2
CHANNELS = {
    "aw": ("awaddr",),
    "w": ("wdata", "wstrb"),
    "b": ("bresp",),
    "ar": ("araddr",),
    "r": ("rdata", "rresp"),
}


# listing:item
class AxilItem(pyuvm.uvm_sequence_item):
    """`address_gap` and `data_gap` delay the two halves of a write separately."""

    def __init__(self, write, address, data=0, strobe=15, address_gap=0, data_gap=0, wait=True):
        super().__init__("transfer")
        self.write, self.address, self.data, self.strobe = write, address, data, strobe
        self.address_gap, self.data_gap = address_gap, data_gap
        self.wait = wait  # False: the next item may start before this one is answered
        self.response = None
        self.answered = Event()

    @property
    def error(self):
        return self.response != OKAY
    # end:item

    def __str__(self):
        kind = "write" if self.write else "read"
        return f"{kind} {self.address:x}, data {self.data:x}, response {self.response}"


# listing:driver
class AxilDriver(pyuvm.uvm_driver):
    rate = 1.0  # how often the driver is ready for an answer

    async def run_phase(self):
        self.dut = cocotb.top
        self.queues = {channel: Queue() for channel in ("aw", "w", "ar")}
        self.writes, self.reads = deque(), deque()
        for channel in self.queues:
            cocotb.start_soon(self.send(channel))
        cocotb.start_soon(self.receive("b", self.writes))
        cocotb.start_soon(self.receive("r", self.reads))
        while True:
            item = await self.seq_item_port.get_next_item()
            if item.write:
                self.writes.append(item)
                self.queues["aw"].put_nowait(((item.address,), item.address_gap))
                self.queues["w"].put_nowait(((item.data, item.strobe), item.data_gap))
            else:
                self.reads.append(item)
                self.queues["ar"].put_nowait(((item.address,), item.address_gap))
            if item.wait:
                await item.answered.wait()
            self.seq_item_port.item_done()
    # end:driver

    # listing:channels
    async def send(self, channel):
        clk, queue = self.dut.aclk, self.queues[channel]
        valid, ready = (getattr(self.dut, channel + end) for end in ("valid", "ready"))
        while True:
            late = queue.empty()
            values, gap = await queue.get()
            for _ in range(gap + late):  # a late item has to find the clock edge first
                await RisingEdge(clk)
            for name, value in zip(CHANNELS[channel], values, strict=True):
                getattr(self.dut, name).value = value
            valid.value = 1
            taken = False
            while not taken:
                await FallingEdge(clk)
                taken = int(ready.value)
                await RisingEdge(clk)
            valid.value = 0

    async def receive(self, channel, waiting):
        clk = self.dut.aclk
        valid, ready = (getattr(self.dut, channel + end) for end in ("valid", "ready"))
        while True:
            await RisingEdge(clk)
            willing = random.random() < self.rate
            ready.value = int(willing)
            await FallingEdge(clk)
            if willing and valid.value == 1 and self.dut.aresetn.value == 1:
                item = waiting.popleft()
                if channel == "r":
                    item.data = int(self.dut.rdata.value)
                item.response = int(getattr(self.dut, channel + "resp").value)
                item.answered.set()
    # end:channels


class Seen:
    """One finished access: when its request was complete, when its answer came, and the values."""

    def __init__(self, write, address, data=0, strobe=0, start=0):
        self.write, self.address, self.data, self.strobe = write, address, data, strobe
        self.start, self.end, self.response = start, None, None

    def __str__(self):
        kind = "write" if self.write else "read"
        return f"{kind} {self.address:x}, data {self.data:x}, cycles {self.start} to {self.end}"


class AxilMonitor(pyuvm.uvm_monitor):
    limit = 200  # cycles without any answer

    def build_phase(self):
        self.ap = pyuvm.uvm_analysis_port("ap", self)
        self.orders = {"address first": 0, "data first": 0, "together": 0}

    async def run_phase(self):
        self.dut = cocotb.top
        self.cycle, self.quiet = 0, 0
        self.addresses, self.datas = deque(), deque()
        self.writes, self.reads = deque(), deque()
        self.waiting = {}
        while True:
            await FallingEdge(self.dut.aclk)
            self.cycle += 1
            if int(self.dut.aresetn.value):
                done = {channel: self.look(channel) for channel in CHANNELS}
                self.collect(done)

    # listing:look
    def look(self, channel):
        """Checks the rules of one channel. Returns the values if they are handed over."""
        valid = int(getattr(self.dut, channel + "valid").value)
        before = self.waiting.pop(channel, None)
        if not valid:
            assert before is None, f"{channel}valid fell before the handshake"
            return None
        values = tuple(int(getattr(self.dut, name).value) for name in CHANNELS[channel])
        assert before in (None, values), f"channel {channel} changed while it was waiting"
        if int(getattr(self.dut, channel + "ready").value):
            return values
        self.waiting[channel] = values
        return None
    # end:look

    # listing:collect
    def collect(self, done):
        for channel, waiting in (("b", self.writes), ("r", self.reads)):
            if int(getattr(self.dut, channel + "valid").value):
                assert waiting, f"{channel}valid without a complete request"
            if done[channel]:
                seen = waiting.popleft()
                seen.end, seen.response = self.cycle, done[channel][-1]
                if channel == "r":
                    seen.data = done["r"][0]
                self.ap.write(seen)
        if done["aw"]:
            self.addresses.append((done["aw"][0], self.cycle))
        if done["w"]:
            self.datas.append((done["w"], self.cycle))
        if self.addresses and self.datas:
            address, first = self.addresses.popleft()
            (data, strobe), second = self.datas.popleft()
            order = "together" if first == second else "address first" if first < second else "data first"
            self.orders[order] += 1
            self.writes.append(Seen(True, address, data, strobe, self.cycle))
        if done["ar"]:
            self.reads.append(Seen(False, done["ar"][0], start=self.cycle))
        self.quiet = 0 if done["b"] or done["r"] else self.quiet + bool(self.writes or self.reads)
        assert self.quiet < self.limit, f"no answer for {self.limit} cycles"
    # end:collect


class OneItem(pyuvm.uvm_sequence):
    def __init__(self, item):
        super().__init__("one")
        self.item = item

    async def body(self):
        await self.start_item(self.item)
        await self.finish_item(self.item)


class AxilAgent(pyuvm.uvm_agent):
    def build_phase(self):
        self.sequencer = pyuvm.uvm_sequencer("sequencer", self)
        self.driver = AxilDriver("driver", self)
        self.monitor = AxilMonitor("monitor", self)

    def connect_phase(self):
        self.driver.seq_item_port.connect(self.sequencer.seq_item_export)

    async def send(self, *values, **more):
        item = AxilItem(*values, **more)
        await OneItem(item).start(self.sequencer)
        return item
