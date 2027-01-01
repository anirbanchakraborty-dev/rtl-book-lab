"""Three tests of the timer behind AXI4-Lite."""

import logging
import random
import sys
from pathlib import Path

import cocotb
import pyuvm
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from pyuvm._reg.uvm_reg_model import uvm_access_e, uvm_check_e

HERE = Path(__file__).resolve().parent
TB = HERE.parent
sys.path[:0] = [
    str(HERE),
    str(TB / "uvm-register-layer"),
    str(TB / "apb-verification-component"),
]

from axil_agent import OKAY, SLVERR, AxilAgent, AxilItem  # noqa: E402
from register_layer import ApbAdapter, Complaints, TimerBlock  # noqa: E402

CONTROL, PERIOD, COUNT, STATUS, IDENT, NOTHING = 0x00, 0x04, 0x08, 0x0C, 0x10, 0x20


# listing:judge
class Judge(pyuvm.uvm_subscriber):
    """Collects every finished access, and judges the reads when all writes are known."""

    def build_phase(self):
        super().build_phase()
        self.seen = []

    def write(self, item):
        self.seen.append(item)

    def check_phase(self):
        writes = [item for item in self.seen if item.write]
        states = [{CONTROL: 0, PERIOD: 0xFFFF, IDENT: 0x54494D31}]
        for item in writes:
            state = dict(states[-1])
            legal = item.address in (CONTROL, PERIOD, STATUS)
            assert item.response == (OKAY if legal else SLVERR), item
            if item.address == CONTROL and item.strobe & 1:
                state[CONTROL] = item.data & 3
            if item.address == PERIOD:
                mask = 0xFF * (item.strobe & 1) + 0xFF00 * (item.strobe >> 1 & 1)
                state[PERIOD] = state[PERIOD] & ~mask | item.data & mask
            states.append(state)
        for item in self.seen:
            if not item.write:
                self.judge_read(item, writes, states)

    def judge_read(self, item, writes, states):
        legal = item.address in (CONTROL, PERIOD, COUNT, STATUS, IDENT)
        assert item.response == (OKAY if legal else SLVERR), item
        if item.address not in states[0]:
            return
        answered = sum(write.end < item.start for write in writes)
        begun = sum(write.start < item.end for write in writes)
        allowed = [state[item.address] for state in states[answered : begun + 1]]
        assert item.data in allowed, f"{item}: expected one of {[hex(v) for v in allowed]}"
# end:judge


class AxilTest(pyuvm.uvm_test):
    def build_phase(self):
        self.agent = AxilAgent("agent", self)
        self.judge = Judge("judge", self)

    def connect_phase(self):
        self.agent.monitor.ap.connect(self.judge.analysis_export)

    async def run_phase(self):
        self.raise_objection()
        dut = cocotb.top
        for name in ("awvalid", "wvalid", "arvalid", "bready", "rready", "awprot", "arprot", "aresetn"):
            getattr(dut, name).value = 0
        cocotb.start_soon(Clock(dut.aclk, 10, unit="ns").start())
        for _ in range(3):
            await RisingEdge(dut.aclk)
        dut.aresetn.value = 1
        await self.stimulus()
        for _ in range(2):
            await RisingEdge(dut.aclk)
        self.drop_objection()


# listing:order
@pyuvm.test()
class OrderTest(AxilTest):
    async def stimulus(self):
        send = self.agent.send
        for data, gaps in ((0x1234, (5, 0)), (0xABCD, (0, 5)), (0x0777, (0, 0))):
            await send(True, PERIOD, data, address_gap=gaps[0], data_gap=gaps[1])
            assert (await send(False, PERIOD)).data == data
        assert (await send(True, IDENT, 1)).response == SLVERR
        assert (await send(False, NOTHING)).response == SLVERR

    def check_phase(self):
        assert self.agent.monitor.orders == {"address first": 1, "data first": 1, "together": 2}
# end:order


# listing:random
@pyuvm.test()
class RandomTest(AxilTest):
    async def stimulus(self):
        self.agent.driver.rate = 0.4
        gaps = (0, 0, 0, 1, 2, 6)
        for number in range(400):
            await self.agent.send(
                random.random() < 0.5,
                random.choice((CONTROL, PERIOD, PERIOD, PERIOD, COUNT, IDENT, NOTHING)),
                random.getrandbits(32),
                random.getrandbits(4),
                address_gap=random.choice(gaps),
                data_gap=random.choice(gaps),
                wait=number % 20 == 19,
            )
        while self.agent.driver.writes or self.agent.driver.reads:
            await RisingEdge(cocotb.top.aclk)

    def check_phase(self):
        assert min(self.agent.monitor.orders.values()) >= 10, self.agent.monitor.orders
# end:random


# listing:adapter
class AxilAdapter(ApbAdapter):
    def reg2bus(self, rw):
        return AxilItem(rw.kind == uvm_access_e.UVM_WRITE, rw.addr, rw.data)


@pyuvm.test()
class RegistersTest(AxilTest):
    """The register model of the APB timer, behind the other bus."""

    async def stimulus(self):
        regs = TimerBlock("regs")
        regs.build(TB / "register-models/timer.toml")
        regs.reset()
        regs.map.set_sequencer(self.agent.sequencer, AxilAdapter())
        regs.map.set_auto_predict(True)
        complaints = Complaints()
        logging.getLogger("RegModel").addHandler(complaints)
        for _ in range(30):
            await random.choice((regs.CONTROL, regs.PERIOD, regs.STATUS)).write(random.getrandbits(32))
            for register in (regs.CONTROL, regs.PERIOD, regs.IDENT):
                await register.mirror(uvm_check_e.UVM_CHECK)
        logging.getLogger("RegModel").removeHandler(complaints)
        assert not complaints.texts, complaints.texts[0]
# end:adapter
