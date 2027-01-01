"""Four tests of the timer that name registers and never an address."""

import logging
import random
import sys
from pathlib import Path

import cocotb
import pyuvm
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from pyuvm._reg.uvm_reg_model import uvm_check_e, uvm_status_e

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / "apb-verification-component")]

from apb_vc import ApbAgent, ApbConfig  # noqa: E402
from register_layer import ApbAdapter, ApbPredictor, Complaints, TimerBlock  # noqa: E402

OK, NOT_OK = uvm_status_e.UVM_IS_OK, uvm_status_e.UVM_NOT_OK
CHECK = uvm_check_e.UVM_CHECK


# listing:base
class LayerTest(pyuvm.uvm_test):
    """Connects the register model to the agent of the last chapter."""

    def build_phase(self):
        config = ApbConfig(cocotb.top)
        self.cdb_set("config", config, "agent")
        self.agent = ApbAgent("agent", self)
        self.predictor = ApbPredictor("predictor", self)
        self.regs = TimerBlock("regs")
        self.regs.build(HERE.parent / "register-models/timer.toml")
        self.complaints = Complaints()
        logging.getLogger("RegModel").addHandler(self.complaints)

    def connect_phase(self):
        self.predictor.map = self.regs.map
        self.agent.monitor.ap.connect(self.predictor.analysis_export)

    def end_of_elaboration_phase(self):
        self.regs.map.set_sequencer(self.agent.sequencer, ApbAdapter())
        self.regs.map.set_auto_predict(False)

    def check_phase(self):
        logging.getLogger("RegModel").removeHandler(self.complaints)
        assert not self.complaints.texts, self.complaints.texts[0]
# end:base

    async def run_phase(self):
        self.raise_objection()
        dut = cocotb.top
        self.agent.config.idle()
        dut.rst.value = 1
        cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
        for _ in range(3):
            await RisingEdge(dut.clk)
        dut.rst.value = 0
        self.regs.reset()
        await self.stimulus()
        await self.agent.bus.settle()
        self.drop_objection()


# listing:names
@pyuvm.test()
class NamesTest(LayerTest):
    """Reads and writes registers by their names."""

    async def stimulus(self):
        regs = self.regs
        assert await regs.IDENT.read() == (OK, 0x54494D31)
        assert await regs.PERIOD.write(0x1234) == OK
        assert await regs.PERIOD.read() == (OK, 0x1234)
        regs.PERIOD.set(0x0055)
        assert regs.PERIOD.get_mirrored_value() == 0x1234, "set alone changes the mirror"
        assert await regs.PERIOD.update() == OK
        assert await regs.PERIOD.read() == (OK, 0x0055)
        assert await regs.IDENT.write(1) == NOT_OK, "IDENT took a write"
# end:names


# listing:walk
@pyuvm.test()
class WalkTest(LayerTest):
    """Checks every register after the reset, and after each of 60 random writes."""

    async def look_at_all(self, skip=()):
        for register in self.regs.get_registers():
            if register not in skip and not any(field.is_volatile() for field in register.get_fields()):
                assert await register.mirror(CHECK) == OK

    async def stimulus(self):
        rng = random.Random(cocotb.RANDOM_SEED)
        await self.look_at_all()
        writable = [r for r in self.regs.get_registers() if any(f.get_access() != "RO" for f in r.get_fields())]
        for _ in range(60):
            assert await rng.choice(writable).write(rng.randrange(2**32)) == OK
            # A running timer may set STATUS by itself, which the model can't foresee.
            await self.look_at_all(skip=[self.regs.STATUS])
# end:walk


# listing:others
@pyuvm.test()
class OthersTest(LayerTest):
    """Somebody else writes the registers too, and the model must keep up."""

    async def stimulus(self):
        rng = random.Random(cocotb.RANDOM_SEED)
        for _ in range(20):
            value = rng.randrange(2**16)
            await self.agent.bus.write(0x04, value)
            await self.agent.bus.settle()
            assert self.regs.PERIOD.get_mirrored_value() == value, "the model missed a write"
            assert await self.regs.PERIOD.mirror(CHECK) == OK
# end:others


# listing:doors
@pyuvm.test()
class DoorsTest(LayerTest):
    """Goes in through one door and looks through the other."""

    async def stimulus(self):
        period = self.regs.PERIOD
        for value in (0x1234, 0xFF00, 0x0001):
            await period.write(value)
            await self.agent.bus.settle()
            assert await period.peek() == (OK, value), f"PERIOD inside the design is not {value:x}"
            if cocotb.SIM_NAME != "GHDL":  # GHDL keeps a poked value too long
                await period.poke(value ^ 0xFFFF)
                assert await period.mirror(CHECK) == OK
# end:doors
