"""The coverage of the stream arbiter, collected in each run and merged over a sweep."""

from bins import Coverpoint, Cross
from cocotb.triggers import FallingEdge, ReadOnly


# listing:model
class ArbiterCoverage:
    """What the tests of the stream arbiter should have reached, sampled at every accepted word."""

    def __init__(self, inputs):
        each = {i: [i] for i in range(inputs)}
        self.offers = Coverpoint("offers", {n: [n] for n in range(1, inputs + 1)})
        self.silence = Coverpoint("silence", {"0": [0], "1-7": range(1, 8), "8+": range(8, 10_000)})
        self.stall = Coverpoint("stall", {"0": [0], "1-15": range(1, 16), "16+": range(16, 10_000)})
        self.turn = Cross(Coverpoint("last", each), Coverpoint("next", each))
        self.wake = Cross(self.silence, self.offers)
        self.points = [self.offers, self.silence, self.stall, self.turn, self.wake]
        # end:model

    # listing:watch
    async def watch(self, dut):
        """Follow one run from its reset, and sample whenever the arbiter accepts a word."""
        last, silence, stall = None, 0, 0
        while True:
            await ReadOnly()
            valid, ready = dut.in_valid.value, dut.in_ready.value
            offers = [i for i in range(len(valid)) if valid[i] == 1]
            taken = [i for i in offers if ready[i] == 1]
            if taken:
                self.offers.sample(len(offers))
                self.silence.sample(silence)
                self.stall.sample(stall)
                self.wake.sample(silence, len(offers))
                if last is not None:
                    self.turn.sample(last, taken[0])
                last, silence, stall = taken[0], 0, 0
            elif offers:
                stall += 1
            else:
                silence += 1
            await FallingEdge(dut.clk)
            # end:watch

    # listing:total
    def merge(self, run):
        """Add what one run has reached."""
        for mine, other in zip(self.points, run.points):
            mine.hits += other.hits

    def holes(self):
        """The bins that no run has reached, by coverpoint."""
        missed = {p.name: [b for b in p.goals() if not p.hits[b]] for p in self.points}
        return {name: bins for name, bins in missed.items() if bins}

    def percent(self):
        """The mean of the coverpoints and crosses, each as the share of its bins that were reached."""
        shares = [sum(p.hits[b] > 0 for b in p.goals()) / len(p.goals()) for p in self.points]
        return 100 * sum(shares) / len(shares)
        # end:total
