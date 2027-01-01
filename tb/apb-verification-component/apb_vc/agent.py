"""The agent, and the two calls that most tests need."""

import pyuvm
from cocotb.triggers import FallingEdge

from .checker import ApbChecker
from .item import ApbItem
from .parts import ApbCoverage, ApbDriver, ApbMonitor


# listing:agent
class ApbAgent(pyuvm.uvm_component):
    """Needs an ApbConfig under the name "config" in the configuration database."""

    def build_phase(self):
        self.config = self.cdb_get("config")
        self.monitor = ApbMonitor.create("monitor", self)
        self.checker = ApbChecker.create("checker", self)
        self.coverage = ApbCoverage.create("coverage", self)
        parts = [self.monitor, self.checker]
        if self.config.active:
            self.sequencer = pyuvm.uvm_sequencer("sequencer", self)
            self.driver = ApbDriver.create("driver", self)
            self.bus = ApbBus(self.config, self.sequencer)
            parts.append(self.driver)
        for part in parts:
            part.config = self.config

    def connect_phase(self):
        self.ap = self.monitor.ap
        self.ap.connect(self.coverage.analysis_export)
        if self.config.active:
            self.driver.seq_item_port.connect(self.sequencer.seq_item_export)
# end:agent


class Transfer(pyuvm.uvm_sequence):
    """Sends one item and returns with its answer."""

    def __init__(self, item):
        super().__init__("transfer")
        self.item = item

    async def body(self):
        await self.start_item(self.item)
        await self.finish_item(self.item)


# listing:bus
class ApbBus:
    """Reads and writes for a test that has no interest in sequences."""

    def __init__(self, config, sequencer):
        self.config, self.sequencer = config, sequencer

    async def send(self, item):
        await Transfer(item).start(self.sequencer)
        return item

    async def write(self, address, data, **more):
        return (await self.send(ApbItem(True, address, data, **more))).error

    async def read(self, address, **more):
        item = await self.send(ApbItem(False, address, **more))
        return item.data, item.error

    async def settle(self):
        """Wait until the last transfer has taken effect, in the middle of the next cycle."""
        await FallingEdge(self.config.clk)
# end:bus
