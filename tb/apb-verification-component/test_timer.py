"""The first user of the package: the timer, with the register tests of the last lab."""

import sys
from pathlib import Path

import cocotb
import pyuvm
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / "register-models")]

from apb_vc import ApbAgent, ApbConfig  # noqa: E402
from register_model import (  # noqa: E402
    RegisterBlock,
    check_bits,
    check_inside,
    check_neighbors,
    check_resets,
)


# listing:timer
@pyuvm.test()
class TimerRegistersTest(pyuvm.uvm_test):
    def build_phase(self):
        self.cdb_set("config", ApbConfig(cocotb.top), "agent")
        self.agent = ApbAgent("agent", self)

    async def run_phase(self):
        self.raise_objection()
        dut = cocotb.top
        dut.rst.value = 1
        cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
        for _ in range(3):
            await RisingEdge(dut.clk)
        dut.rst.value = 0
        block = RegisterBlock(HERE.parent / "register-models" / "timer.toml", self.agent.bus, dut)
        for check in (check_resets, check_bits, check_neighbors, check_inside):
            await check(block)
        assert not block.faults, block.faults[0]
        self.drop_objection()
# end:timer
