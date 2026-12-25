"""One run of the stream arbiter's testbench together with its coverage."""

import cocotb
from arbiter_coverage import ArbiterCoverage
from bench import Bench
from cocotb.triggers import FallingEdge
from scoreboard import ArbiterModel, Scoreboard
from stream import Word
from traffic import PAUSE, SinkWishes, next_data, pick


# listing:covered
class CoveredRun:
    """A bench with weighted traffic, and the coverage of this run alone."""

    def __init__(self, dut, rng):
        self.dut = dut
        self.rng = rng
        inputs = len(dut.in_valid)
        wish = SinkWishes(rng).wish
        self.bench = Bench(dut, lambda: pick(rng, PAUSE), wish, Scoreboard(ArbiterModel(inputs)))
        self.coverage = ArbiterCoverage(inputs)
        self.sent = 0

    async def start(self):
        await self.bench.start()
        cocotb.start_soon(self.coverage.watch(self.dut))

    def send(self, active, count):
        """Give each active input count more words."""
        for i in active:
            data = 0
            for _ in range(count):
                data = next_data(self.rng, len(self.dut.out_data), data)
                self.bench.drivers[i].todo.put_nowait(Word(i, data))
        self.sent += count * len(active)

    async def accepted(self):
        """Wait until the arbiter has accepted every word sent so far."""
        while self.bench.scoreboard.accepted < self.sent:
            await FallingEdge(self.dut.clk)
        # end:covered
