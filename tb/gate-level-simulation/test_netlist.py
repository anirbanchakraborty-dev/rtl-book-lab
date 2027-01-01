"""The tests of the UART peripheral, in a form that its netlist can run too."""

import sys
from pathlib import Path

import cocotb
import pyuvm
from cocotb.triggers import ReadOnly, RisingEdge

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent / "capstone-build"), str(HERE.parent / "register-models")]

import test_apb_uart as capstone  # noqa: E402
from register_model import (  # noqa: E402
    RegisterBlock,
    check_bits,
    check_neighbors,
    check_resets,
)


# listing:known
async def outputs_are_known(dut):
    """After the reset, every output that means something is 0 or 1 at every clock edge."""
    while True:
        await RisingEdge(dut.clk)
        await ReadOnly()
        if dut.rst.value != 0:
            continue
        outputs = [dut.tx, dut.irq, dut.pready]
        if dut.psel.value == 1 and dut.penable.value == 1 and dut.pready.value == 1:
            outputs += [dut.pslverr]
            if dut.pwrite.value == 0 and dut.pslverr.value == 0:
                outputs += [dut.prdata]
        for output in outputs:
            assert output.value.is_resolvable, f"{output._name} is {output.value}"
# end:known


# listing:base
class NetlistTest(capstone.UartTest):
    """The base of the capstone's tests, with a watch on unknown values."""

    async def run_phase(self):
        cocotb.start_soon(outputs_are_known(cocotb.top))
        await super().run_phase()
# end:base


# listing:power
@pyuvm.test()
class PowerUpTest(NetlistTest):
    """The line to the other end is never low before a byte is sent. It runs first, before any reset."""

    async def body(self, dut):
        assert not self.was_low, "tx was 0 before the reset"

    async def run_phase(self):
        self.was_low = False
        watch = cocotb.start_soon(self.watch(cocotb.top))
        await super().run_phase()
        watch.cancel()

    async def watch(self, dut):
        while True:
            await RisingEdge(dut.clk)
            self.was_low |= dut.tx.value == 0
# end:power


# listing:tests
@pyuvm.test()
class FrontDoorTest(NetlistTest):
    """The register tests that use the bus only."""

    async def body(self, dut):
        block = RegisterBlock(Path(capstone.HERE) / "uart.toml", self.bus, dut)
        for check in (check_resets, check_bits, check_neighbors):
            await check(block)
        assert not block.faults, block.faults[0]


@pyuvm.test()
class SendTest(NetlistTest):
    body = capstone.SendTest.body


@pyuvm.test()
class ReceiveTest(NetlistTest):
    body = capstone.ReceiveTest.body


@pyuvm.test()
class InterruptTest(NetlistTest):
    body = capstone.InterruptTest.body


@pyuvm.test()
class BothWaysTest(NetlistTest):
    body = capstone.BothWaysTest.body
# end:tests
