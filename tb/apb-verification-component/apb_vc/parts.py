"""The driver, the monitor and the coverage of the agent."""

from collections import Counter

import pyuvm
from cocotb.triggers import FallingEdge, RisingEdge
from cocotb.utils import get_sim_time

from .item import ApbItem


# listing:driver
class ApbDriver(pyuvm.uvm_driver):
    async def run_phase(self):
        bus, edge = self.config, None
        bus.idle()
        while True:
            item = await self.seq_item_port.get_next_item()
            if get_sim_time() != edge:  # asked for between two clock edges
                await RisingEdge(bus.clk)
            await self.drive(bus, item)
            edge = get_sim_time()
            self.seq_item_port.item_done()

    async def drive(self, bus, item):
        for _ in range(item.gap):
            await RisingEdge(bus.clk)
        strobe = bus.all_strobes if item.strobe is None else item.strobe
        bus.drive("psel", 1)
        bus.drive("penable", 0)
        bus.drive("pwrite", int(item.write))
        bus.drive("paddr", item.address)
        bus.drive("pwdata", item.data if item.write else 0)
        bus.drive("pstrb", strobe if item.write else 0)
        await RisingEdge(bus.clk)
        bus.drive("penable", 1)
        for _ in range(bus.limit + 1):
            await FallingEdge(bus.clk)
            if bus.value("pready", missing=1):
                break
        else:
            raise AssertionError(f"{self.get_full_name()}: no end after {bus.limit} wait states: {item}")
        item.error = bus.value("pslverr") == 1
        if not item.write:
            item.data = bus.value("prdata")
        await RisingEdge(bus.clk)
        bus.drive("psel", 0)
        bus.drive("penable", 0)
# end:driver


# listing:monitor
class ApbMonitor(pyuvm.uvm_component):
    """Publishes every transfer that ends on the bus."""

    def build_phase(self):
        self.ap = pyuvm.uvm_analysis_port("ap", self)

    async def run_phase(self):
        bus, waits = self.config, 0
        while True:
            await FallingEdge(bus.clk)
            if bus.rst.value != 0 or bus.value("psel") == 0 or bus.value("penable") == 0:
                waits = 0
            elif bus.value("pready", missing=1) == 0:
                waits += 1
            else:
                write = bus.value("pwrite") == 1
                item = ApbItem(write, bus.value("paddr"), bus.value("pwdata" if write else "prdata"))
                item.strobe = bus.value("pstrb", missing=bus.all_strobes if write else 0)
                item.error, item.waits = bus.value("pslverr") == 1, waits
                waits = 0
                self.ap.write(item)
# end:monitor


# listing:coverage
class ApbCoverage(pyuvm.uvm_subscriber):
    """Counts the kinds of transfers that were seen on the bus."""

    def build_phase(self):
        self.seen = Counter()

    def write(self, item):
        self.seen["write" if item.write else "read", "error" if item.error else "ok"] += 1

    def missing(self):
        kinds = [(way, end) for way in ("write", "read") for end in ("ok", "error")]
        return [" ".join(kind) for kind in kinds if not self.seen[kind]]
# end:coverage
