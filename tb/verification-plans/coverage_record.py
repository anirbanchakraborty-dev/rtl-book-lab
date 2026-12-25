"""A record of the situations that a test has reached. It watches and never judges."""

from collections import Counter

from cocotb.triggers import FallingEdge, ReadOnly

# listing:situations
SITUATIONS = [
    "several inputs offer at once",
    "an input offers while the output is stalled",
    "the input that is next in turn is silent",
    "a word leaves and the next one enters",
    "a reset meets a waiting word",
]
# end:situations


class Coverage:
    def __init__(self, dut, reached=None):
        self.dut = dut
        self.lines = len(dut.in_valid)
        self.reached = Counter() if reached is None else reached
        self.last = self.lines - 1

    # listing:sample
    def sample(self):
        """Count the situations of one clock, from the signals just before its edge."""
        dut = self.dut
        offers = [i for i in range(self.lines) if dut.in_valid.value[i] == 1]
        moved = [i for i in offers if dut.in_ready.value[i] == 1]
        full = dut.out_valid.value == 1
        taken = full and dut.out_ready.value == 1
        reset = dut.rst.value == 1
        seen = [
            len(offers) > 1,
            bool(offers) and full and not taken,
            bool(offers) and (self.last + 1) % self.lines not in offers,
            bool(moved) and taken,
        ]
        for name, now in zip(SITUATIONS, seen + [False]):
            self.reached[name] += now and not reset
        self.reached[SITUATIONS[-1]] += reset and full
        # end:sample
        if reset:
            self.last = self.lines - 1
        elif moved:
            self.last = moved[0]

    async def watch(self):
        """Sample every clock in the background, for tests that drive the pins themselves."""
        while True:
            await ReadOnly()
            self.sample()
            await FallingEdge(self.dut.clk)

    def missing(self):
        return [name for name in SITUATIONS if not self.reached[name]]
