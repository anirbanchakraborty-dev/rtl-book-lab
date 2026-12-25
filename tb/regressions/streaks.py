"""The coverage of the stream arbiter with one more coverpoint, the length of a streak."""

import cocotb
from arbiter_coverage import ArbiterCoverage
from bins import Coverpoint
from cocotb.triggers import FallingEdge, ReadOnly


# listing:streaks
class StreakCoverage(ArbiterCoverage):
    """What ArbiterCoverage counts, and how many words in a row come from one input."""

    def __init__(self, inputs):
        super().__init__(inputs)
        self.streak = Coverpoint("streak", {"1": [1], "2-15": range(2, 16), "16+": range(16, 10_000)})
        self.points.append(self.streak)

    async def watch(self, dut):
        cocotb.start_soon(super().watch(dut))
        last, streak = None, 0
        while True:
            await ReadOnly()
            taken = int(dut.in_valid.value) & int(dut.in_ready.value)
            if taken:
                streak = streak + 1 if taken == last else 1
                last = taken
                self.streak.sample(streak)
            await FallingEdge(dut.clk)
            # end:streaks

    def reached(self):
        """The bins with at least one hit, each with the name of its coverpoint."""
        return {(point.name, goal) for point in self.points for goal in point.goals() if point.hits[goal]}
