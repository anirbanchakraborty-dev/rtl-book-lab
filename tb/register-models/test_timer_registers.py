"""The registers of the timer, tested from their description alone."""

import sys
from pathlib import Path

import cocotb
import pyuvm
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge, RisingEdge

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "apb-registers"))

from apb_agent import ApbAgent, ApbItem  # noqa: E402
from register_model import (  # noqa: E402
    RegisterBlock,
    check_bits,
    check_inside,
    check_neighbors,
    check_resets,
)


# listing:bus
class Transfer(pyuvm.uvm_sequence):
    """Sends one item and returns with its answer."""

    def __init__(self, item):
        super().__init__("transfer")
        self.item = item

    async def body(self):
        await self.start_item(self.item)
        await self.finish_item(self.item)


class AgentBus:
    """What the register model needs from a bus, made from the APB agent."""

    def __init__(self, sequencer):
        self.sequencer = sequencer

    async def write(self, address, data):
        item = ApbItem(True, address, data)
        await Transfer(item).start(self.sequencer)
        return item.error

    async def read(self, address):
        item = ApbItem(False, address)
        await Transfer(item).start(self.sequencer)
        return item.data, item.error

    async def settle(self):
        """Wait until the last transfer has taken effect, in the middle of the next cycle."""
        await FallingEdge(cocotb.top.clk)
# end:bus


# listing:test
class RegisterTest(pyuvm.uvm_test):
    """Reset the timer and run one test of the register model on it."""

    def build_phase(self):
        self.agent = ApbAgent("agent", self)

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
        await FallingEdge(dut.clk)
        self.block = RegisterBlock(HERE / "timer.toml", AgentBus(self.agent.sequencer), dut)
        await self.stimulus(self.block)
        self.drop_objection()

    def check_phase(self):
        faults = self.block.faults
        self.logger.info(f"{self.block.checks} checks, {len(faults)} of them failed")
        assert self.block.checks > 0, "nothing was checked"
        assert not faults, faults[0]


@pyuvm.test()
class ResetTest(RegisterTest):
    async def stimulus(self, block):
        await check_resets(block)
# end:test


@pyuvm.test()
class BitTest(RegisterTest):
    async def stimulus(self, block):
        await check_bits(block)


@pyuvm.test()
class NeighborTest(RegisterTest):
    async def stimulus(self, block):
        await check_neighbors(block)


@pyuvm.test()
class InsideTest(RegisterTest):
    async def stimulus(self, block):
        await check_inside(block)
