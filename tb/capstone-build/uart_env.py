"""The environment of the UART peripheral: two agents and a scoreboard between them."""

import sys
from pathlib import Path

import cocotb
import pyuvm

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / "apb-verification-component")]

from apb_vc import ApbAgent, ApbConfig  # noqa: E402
from uart_agent import UartAgent, UartConfig  # noqa: E402

CONTROL, SPEED, STATUS, DATA, IDENT = 0x00, 0x04, 0x08, 0x0C, 0x10
DEPTH = 16


class Listener(pyuvm.uvm_subscriber):
    """Hands every item to one method of the scoreboard."""

    def write(self, item):
        self.report(item)


# listing:scoreboard
class UartScoreboard(pyuvm.uvm_scoreboard):
    """Bytes written to DATA must leave on the line. Frames on the line must be read from DATA."""

    def build_phase(self):
        self.to_send, self.received = [], []
        self.sent = self.read = self.lost = 0
        for name in ("transfer", "departure", "arrival"):
            listener = Listener(name + "s", self)
            listener.report = getattr(self, name)
            setattr(self, name + "s", listener)

    def transfer(self, item):
        """A transfer on the bus."""
        if item.address != DATA or item.error:
            return
        if item.write:
            if item.strobe & 1:
                self.to_send.append(item.data & 0xFF)
        elif item.data:
            assert self.received, f"DATA gives {item.data:03x}, but no byte is waiting"
            frame = self.received.pop(0)
            expected = 1 << 9 | (not frame.stop) << 8 | frame.data
            assert item.data == expected, f"DATA gives {item.data:03x}, expected {expected:03x}"
            self.read += 1
        else:
            assert not self.received, f"DATA gives nothing, but {self.received[0]} is waiting"

    def departure(self, frame):
        """A frame from the design."""
        assert self.to_send, f"{frame} left, but nothing was written"
        expected = self.to_send.pop(0)
        assert frame.stop and frame.data == expected, f"{frame} left, expected {expected:02x}"
        self.sent += 1

    def arrival(self, frame):
        """A frame to the design. It is lost if 16 others are waiting."""
        if len(self.received) < DEPTH:
            self.received.append(frame)
        else:
            self.lost += 1

    def check_phase(self):
        assert not self.to_send, f"{len(self.to_send)} bytes were written and never left"
        assert not self.received, f"{len(self.received)} frames arrived and were never read"
        self.logger.info(f"{self.sent} bytes left, {self.read} were read, {self.lost} were lost")
# end:scoreboard


# listing:env
class UartEnv(pyuvm.uvm_env):
    def build_phase(self):
        top = cocotb.top
        self.cdb_set("config", ApbConfig(top), "bus")
        self.cdb_set("config", UartConfig(top.rx, top.tx, self.cdb_get("bit")), "line")
        self.bus = ApbAgent("bus", self)
        self.line = UartAgent("line", self)
        self.scoreboard = UartScoreboard.create("scoreboard", self)

    def connect_phase(self):
        self.bus.ap.connect(self.scoreboard.transfers.analysis_export)
        self.line.from_design.ap.connect(self.scoreboard.departures.analysis_export)
        self.line.to_design.ap.connect(self.scoreboard.arrivals.analysis_export)
# end:env
