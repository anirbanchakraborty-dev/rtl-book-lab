"""The coverage of the UART peripheral: which situations of the plan have been reached."""

import sys
from pathlib import Path

import cocotb
import pyuvm
from cocotb.triggers import FallingEdge, RisingEdge

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "functional-coverage"))

from bins import Coverpoint, Cross  # noqa: E402
from uart_env import DATA, DEPTH, SPEED, STATUS, Listener  # noqa: E402

LOST = 4  # the bit of STATUS
TOTAL = set()  # the bins that were reached by any test of this simulation
LEVELS = {"empty": [0], "in between": range(1, DEPTH), "full": [DEPTH]}


# listing:points
def coverpoints():
    """The situations that matter, one coverpoint for each question of the plan."""
    to_send, waiting = Coverpoint("to send", LEVELS), Coverpoint("waiting", LEVELS)
    frame = Coverpoint("frame", {"good": [1], "broken": [0]})
    busy = Coverpoint("transmitter", {"idle": [0], "at work": [1]})
    return {
        "divisor": Coverpoint("divisor", {"0": [0], "1": [1], "2": [2], "more": range(3, 1 << 16)}),
        "write": Coverpoint("write to DATA", {"stored": [0], "refused": [1]}),
        "read": Coverpoint("read of DATA", {"nothing": [0], "good": [2], "broken": [3]}),
        "levels": Cross(to_send, waiting),
        "arrival": Cross(frame, busy),
        "room": Cross(Coverpoint("queue at arrival", LEVELS), busy),
        "meeting": Coverpoint("read meets arrival", LEVELS),
        "sign": Coverpoint("write to STATUS after a loss", {"0": [0], "1": [1]}),
        "clearing": Coverpoint("loss", {"meets a clearing write": [1], "alone": [0]}),
    }


def bins(points):
    """The names of all bins with the number of hits of each."""
    return {
        f"{point.name}: {goal if isinstance(goal, str) else ', '.join(goal)}": point.hits[goal]
        for point in points.values()
        for goal in point.goals()
    }
# end:points


class UartCoverage(pyuvm.uvm_component):
    """Counts what the monitors report. It never judges the design."""

    def build_phase(self):
        self.points, self.status = coverpoints(), 0
        self.transfers = Listener("transfers", self)
        self.transfers.report = self.transfer

    # listing:sampling
    def transfer(self, item):
        if item.address == SPEED and item.write:
            self.points["divisor"].sample(item.data & 0xFFFF)
        elif item.address == DATA and item.write:
            self.points["write"].sample(int(item.error))
        elif item.address == DATA:
            self.points["read"].sample(item.data >> 8)
        elif item.address == STATUS and item.write:
            if self.status & LOST:
                self.points["sign"].sample(int(item.data & LOST != 0))
        elif item.address == STATUS:
            self.status = item.data
            self.points["levels"].sample(item.data >> 16 & 31, item.data >> 8 & 31)

    async def run_phase(self):
        """Looks inside the design, at the cycle in which the receiver hands over a byte."""
        dut = cocotb.top
        await FallingEdge(dut.rst)
        while True:
            await RisingEdge(dut.arrived)
            await FallingEdge(dut.clk)
            level, busy = int(dut.received.value), int(dut.busy.value)
            self.points["arrival"].sample(int(not int(dut.arrived_error.value)), busy)
            self.points["room"].sample(level, busy)
            if dut.received_ready.value == 1:
                self.points["meeting"].sample(level)
            if dut.arrived_ready.value == 0:
                access = dut.psel.value == 1 and dut.penable.value == 1 and dut.pwrite.value == 1
                clears = access and int(dut.paddr.value) == STATUS and int(dut.pwdata.value) & LOST
                self.points["clearing"].sample(int(bool(clears)))
    # end:sampling

    def reached(self):
        return {name for name, hits in bins(self.points).items() if hits}

    def report_phase(self):
        """Adds the bins of this test to those of the whole simulation."""
        TOTAL.update(self.reached())
