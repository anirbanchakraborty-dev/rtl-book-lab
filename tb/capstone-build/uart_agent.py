"""An agent for a serial line: it sends frames to the design and watches both wires."""

from dataclasses import dataclass

import pyuvm
from cocotb.triggers import FallingEdge, Timer


# listing:item
@dataclass
class UartConfig:
    to_design: object    # the wire that the agent drives
    from_design: object  # the wire that the design drives
    bit: float           # the length of a bit in nanoseconds


class UartItem(pyuvm.uvm_sequence_item):
    """One frame. `gap` is the rest before it, in bits, and `stop` is the value of its stop bit."""

    def __init__(self, data, stop=1, gap=0):
        super().__init__("frame")
        self.data, self.stop, self.gap = data, stop, gap

    def __str__(self):
        return f"{self.data:02x}" + ("" if self.stop else " without a stop bit")
# end:item


# listing:driver
class UartDriver(pyuvm.uvm_driver):
    async def run_phase(self):
        line = self.config.to_design
        while True:
            item = await self.seq_item_port.get_next_item()
            bit = self.config.bit  # read for every frame, because a test may change the speed
            pause = round(item.gap * bit)
            if pause:  # cocotb refuses to wait for a time of 0
                await Timer(pause, "ns")
            for value in (0, *(item.data >> n & 1 for n in range(8)), item.stop):
                line.value = value
                await Timer(round(bit), "ns")
            if not item.stop:
                line.value = 1  # a broken frame is followed by a rest, so that the next one can begin
                await Timer(round(bit), "ns")
            self.seq_item_port.item_done()
# end:driver


# listing:monitor
class UartMonitor(pyuvm.uvm_component):
    """Reads the frames on one wire, whoever sent them."""

    def build_phase(self):
        self.ap = pyuvm.uvm_analysis_port("ap", self)

    async def run_phase(self):
        while True:
            await FallingEdge(self.line)
            await Timer(round(self.config.bit * 1.5), "ns")
            data = 0
            for n in range(8):
                data |= int(self.line.value) << n
                await Timer(round(self.config.bit), "ns")
            self.ap.write(UartItem(data, int(self.line.value)))
# end:monitor


# listing:agent
class UartAgent(pyuvm.uvm_component):
    """Needs a UartConfig under the name "config" in the configuration database."""

    def build_phase(self):
        self.config = self.cdb_get("config")
        self.sequencer = pyuvm.uvm_sequencer("sequencer", self)
        self.driver = UartDriver.create("driver", self)
        self.to_design = UartMonitor.create("to_design", self)
        self.from_design = UartMonitor.create("from_design", self)
        self.to_design.line = self.config.to_design
        self.from_design.line = self.config.from_design
        for part in (self.driver, self.to_design, self.from_design):
            part.config = self.config

    def connect_phase(self):
        self.driver.seq_item_port.connect(self.sequencer.seq_item_export)
# end:agent


class SendFrames(pyuvm.uvm_sequence):
    def __init__(self, items):
        super().__init__("frames")
        self.items = items

    async def body(self):
        for item in self.items:
            await self.start_item(item)
            await self.finish_item(item)
