"""An APB agent for pyuvm: one item is one transfer, and the agent drives it and watches the bus."""

import cocotb
import pyuvm
from cocotb.triggers import FallingEdge, RisingEdge

LIMIT = 16  # cycles in the access phase before a transfer counts as stuck


# listing:item
class ApbItem(pyuvm.uvm_sequence_item):
    """One transfer. The driver fills in `data` of a read, and `error`."""

    def __init__(self, write, address, data=0, strobe=0xF, gap=0):
        super().__init__("transfer")
        self.write, self.address, self.data = write, address, data
        self.strobe = strobe if write else 0
        self.gap, self.error = gap, None

    def __str__(self):
        kind = "write" if self.write else "read"
        end = ", error" if self.error else ""
        return f"{kind} {self.address:02x}, data {self.data:08x}, strobe {self.strobe:04b}{end}"
# end:item


class ApbDriver(pyuvm.uvm_driver):
    async def run_phase(self):
        while True:
            item = await self.seq_item_port.get_next_item()
            await self.drive(cocotb.top, item)
            self.seq_item_port.item_done()

    # listing:drive
    async def drive(self, dut, item):
        for _ in range(item.gap):
            await RisingEdge(dut.clk)
        dut.psel.value, dut.penable.value = 1, 0
        dut.pwrite.value = item.write
        dut.paddr.value = item.address
        dut.pwdata.value = item.data if item.write else 0
        dut.pstrb.value = item.strobe
        await RisingEdge(dut.clk)
        dut.penable.value = 1
        for _ in range(LIMIT):
            await FallingEdge(dut.clk)
            if dut.pready.value == 1:
                break
        else:
            raise AssertionError(f"no end after {LIMIT} cycles: {item}")
        item.error = dut.pslverr.value == 1
        if not item.write:
            item.data = int(dut.prdata.value)
        await RisingEdge(dut.clk)
        dut.psel.value, dut.penable.value = 0, 0
    # end:drive


# listing:monitor
class ApbMonitor(pyuvm.uvm_component):
    def build_phase(self):
        self.ap = pyuvm.uvm_analysis_port("ap", self)

    async def run_phase(self):
        dut = cocotb.top
        while True:
            await FallingEdge(dut.clk)
            if dut.rst.value == 0 and dut.psel.value == 1 and dut.penable.value == 1 and dut.pready.value == 1:
                write = dut.pwrite.value == 1
                data = int(dut.pwdata.value if write else dut.prdata.value)
                item = ApbItem(write, int(dut.paddr.value), data, int(dut.pstrb.value))
                item.error = dut.pslverr.value == 1
                self.ap.write(item)
# end:monitor


class ApbAgent(pyuvm.uvm_agent):
    def build_phase(self):
        self.sequencer = pyuvm.uvm_sequencer("sequencer", self)
        self.driver = ApbDriver("driver", self)
        self.monitor = ApbMonitor("monitor", self)

    def connect_phase(self):
        self.driver.seq_item_port.connect(self.sequencer.seq_item_export)
